.global brainfuck

.data
writeReadFormat: .asciz "%c"

.bss
memory: .skip 32768			# reserve space for memory - 1 KB or 1024 cells

.text
# Your brainfuck subroutine will receive one argument:
# a zero termianted string containing the code to execute.
brainfuck:
	pushq %rbp
	movq %rsp, %rbp

	pushq %r12				# r12 - character pointer
	pushq %r13				# r13 - cell number counter
	pushq %r14				# r14 - pointer to first cell
	pushq %r15				# r15 - flag for skipping/looping - -1: do nothing, 
							#									anthing else: skip until r15 = rbx, 
	pushq %rbx				# rbx - open brackets counter
	pushq $0				# filler value to keep stack aligned

	movq %rdi, %r12			# save character pointer
	movq $0, %r13			# save memory pointer
	mov $memory, %r13		# save address of first memory cell  
	mov $-1, %r15			# reset register values
	mov $0, %rbx

	loop:
		movq (%r12), %r10	# r10 - character value
		andq $0xFF, %r10	# bitmask to get the last character

		cmp $0, %r10		# check for end of program condition
		je endLoop

		# if flag is skip
		cmp $-1, %r15
		je checkCharacter

		cmp $93, %r10
		je blockEnd

		cmp $91, %r10
		je blockStart

		jmp shiftToNextChar

	checkCharacter:
		# if character is '>'
		cmp $62, %r10		# check for > - move to next cell
		je pointerRight

		# if character is '<'
		cmp $60, %r10		# check for < - move to previous cell
		je pointerLeft

		# if character is '+'
		cmp $43, %r10 		# check for + - increment value in current cell
		je incrementCell

		# if character is '-'
		cmp $45, %r10 		# check for - - decrease value in current cell
		je decrementCell

		# if character is '.'
		cmp $46, %r10 		# check for . - print current cell
		je printCell

		# if character is ','
		cmp $44, %r10 		# check for , - read value from console and save into current cell
		je readCell

		# if character is '['
		cmp $91, %r10 		# check for [ - start of loop/if block	
		je blockStart

		# if character is ']'
		cmp $93, %r10 		# check for ] - end of loop/if block
		je blockEnd

		jmp shiftToNextChar	# ignore any other characters

		pointerRight:
			inc %r13		# add 1 to memory pointer
			jmp shiftToNextChar

		pointerLeft:
			dec %r13		# subtract 1 from memory pointer
			jmp shiftToNextChar

		incrementCell:
			mov (%r13), %r8
			inc %r8
			mov %r8, (%r13) # add 1 to cell value

			jmp shiftToNextChar

		decrementCell:
			mov (%r13), %r8
			dec %r8
			mov %r8, (%r13) # decrease cell value by 1

			jmp shiftToNextChar

		printCell:
			mov $writeReadFormat, %rdi
			mov (%r13), %r8
			and $0xFF, %r8
			mov %r8, %rsi
			mov $0, %rax
			call printf		# print character into console

			jmp shiftToNextChar

		readCell:
			sub $16, %rsp	# reserve 16 bytes in the stack to keep it aligned

			mov $writeReadFormat, %rdi
			lea 8(%rsp), %rsi
			mov $0, %rax
			call scanf

			pop (%r13)
			pop (%r13)	# pop twice to keep the stack aligned

			jmp shiftToNextChar

		blockStart:
			inc %rbx

			# if flag is skip
			cmp $-1, %r15
			jne shiftToNextChar

			# if cell is 0
			mov (%r13), %r8
			and $0xFF, %r8
			cmp $0, %r8		# start counting if cell is not 0 and skip until ] if 0
			je startSkip

			# if cell is not 0
			pushq %r12	 	# push old character pointer
			pushq %r12
			jmp shiftToNextChar

			startSkip:		# set flag to skip insctructions
				mov %rbx, %r15
				dec %r15

			jmp shiftToNextChar

		blockEnd:
			dec %rbx	# decrease nested brackets counter

			# if flag is skip
			cmp $-1, %r15
			jne handleSkip

			# if cell is 0
			mov (%r13), %r8
			and $0xFF, %r8
			cmp $0, %r8
			je handleEndBlock

			# if cell is not 0
			pop %r12
			pop %r12
			dec %r12
			jmp shiftToNextChar

			handleSkip:
				# if counter is at 0
				cmp %r15, %rbx
				jne shiftToNextChar

				movq $-1, %r15
				jmp shiftToNextChar

			handleEndBlock:
				pop %r8
				pop %r8

			jmp shiftToNextChar

		shiftToNextChar:
			inc %r12	# increment pointer to the next character address
			jmp loop

	endLoop:

	popq %rbx
	popq %rbx
	popq %r15				# pop old register values in reverse order
	popq %r14
	popq %r13
	popq %r12

	movq %rbp, %rsp
	popq %rbp
	ret
