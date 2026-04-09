def remove_duplicates(input_string):
    result = ""
    # Loop through every character in the string
    for char in input_string:
        # Check if the character is not already in the result
        if char not in result:
            result += char
    return result

# Example Usage
user_input = "bananas"
print(f"Original: {user_input}")
print(f"Unique: {remove_duplicates(user_input)}")