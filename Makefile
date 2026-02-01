# Makefile for BANGLANG Lexer

# Define the Flex source file
LEX_SRC = banglang.l

# Define the generated C source file from Flex
LEX_C_OUT = lex.yy.c

# Define the final lexer executable
LEX_EXE = banglang_lexer

# Define the test file for the lexer
TEST_FILE = test.bgl

# Default target: builds the lexer executable
all: $(LEX_EXE)

# Rule to build the lexer executable
$(LEX_EXE): $(LEX_C_OUT)
	@echo "Compiling $(LEX_C_OUT) into $(LEX_EXE)..."
	gcc $(LEX_C_OUT) -o $(LEX_EXE)

# Rule to generate the C source file from the Flex source
$(LEX_C_OUT): $(LEX_SRC)
	@echo "Generating $(LEX_C_OUT) from $(LEX_SRC) using flex..."
	flex $(LEX_SRC)

# Target to run the lexer on the test file
test: $(LEX_EXE) $(TEST_FILE)
	@echo "Running lexer on $(TEST_FILE)..."
	./$(LEX_EXE) $(TEST_FILE)

# Target to clean up generated files
clean:
	@echo "Cleaning up generated files..."
	rm -f $(LEX_C_OUT) $(LEX_EXE)

.PHONY: all test clean