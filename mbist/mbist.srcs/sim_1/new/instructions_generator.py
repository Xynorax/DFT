import requests
import ast
user_input_decode = "None"
user_input_decode_prompt_response = "None"


def encode(operation, sequence_end, program_end):
    op = operation[0]
    pattern = operation[1]
    direction = operation[2]
    dir_bit = '1' if direction == "up" else '0'
    we_bit = '1' if op == "write" else '0'
    pattern_bit = pattern
    if program_end:
        opcode = "11111"
    elif sequence_end:
        opcode = "00001" 
    else:
        opcode = "00000"

    return dir_bit + we_bit + pattern_bit + opcode

def parse_operations(operations_string):
    lines = [line.strip() for line in operations_string.splitlines() if line.strip()]
    operations = []
    operations.append(128) # First line is the number of addresses, which is 128 in this case
    for line in lines:
        line_parts = line.split()
        if line_parts[0].lower() == "write":
            op = "write"
        elif line_parts[0].lower() == "read":
            op = "read"
        else:
            raise ValueError(f"Invalid operation: {line_parts[0]}")
        
        if line_parts[1] not in ['0', '1']:
            raise ValueError(f"Invalid pattern: {line_parts[1]}")
        if line_parts[2].lower() not in ["up", "down"]:
            raise ValueError(f"Invalid direction: {line_parts[2]}")
        
        pattern = line_parts[1]
        direction = line_parts[2]

        operations.append((op, pattern, direction))


    return operations

user_input = input("Enter your command: ")
user_input_decode_prompt = f"""
You are an MBIST test generator.

Generate a correct test sequence according to the request.

Request:
{user_input}

Output format (STRICT):
- Each line must be one operation
- Use ONLY these formats:
  Write <0 or 1> up
  Write <0 or 1> down
  Read <0 or 1> up
  Read <0 or 1> down

Rules:
- No explanations
- No extra text after or before the operations
- No empty lines
- No punctuation
- ONLY output the operations
- DONOT output "Here is the requested operations:" or similar text
"""
user_input_decode = requests.post(
    "http://localhost:11434/api/generate",
    json={
        "model": "qwen2.5:7b",
        "prompt": user_input_decode_prompt,
        "stream": False,
        "options": {
            "temperature": 0
        }
    }
)
user_input_decode_prompt_response = user_input_decode.json()["response"]
print(user_input_decode.json()["response"])  # Print the raw response for debugging



operations = parse_operations(user_input_decode_prompt_response)
print(operations)  # Print the parsed operations for debugging

addresses_number = int(operations[0])  # The first element is the number of addresses
instructions = []
for operation in operations[1:]:  # Skip the first element (addresses number)
    for address in range(addresses_number):
        if address == addresses_number - 1:
            if operation == operations[-1]:  # Last operation in the list
                encoded_instruction = encode(operation, sequence_end=True, program_end=True)
            else:
                encoded_instruction = encode(operation, sequence_end=True, program_end=False)
        else:
            encoded_instruction = encode(operation, sequence_end=False, program_end=False)
        instructions.append(encoded_instruction)

# Write the instructions to a mem file
with open("instructions.mem", "w") as f:
    for instr in instructions:
        f.write(instr + "\n")