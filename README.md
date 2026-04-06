Address generator: Selects which address to be tested next
Data generator: Which data to be written.
Instruction sequencer: Reads the instructions memory to output the control signals
Comparator: Compares expected data to output data

Instructions_generator.py under DFT\mbist\mbist.srcs\sim_1\new uses agentic AI to generate the instructions:
1. Waits for user input (Example: "Detect SAF")
2. Uses llama qwen2.5 model to generate a test pattern in string format
3. The test pattern is parsed and written as binary to instructions.mem
