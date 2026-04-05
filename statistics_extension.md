# Banglang-Stat: Statistical Extensions

To specialize the Banglang compiler for statistics and numerical fields, several new keywords have been added to the lexical analyzer. These keywords allow the language to natively support statistical operations.

## New Statistical Keywords

| Keyword | Token Name | Meaning | Use Case |
| :--- | :--- | :--- | :--- |
| `gor` | `TOKEN_KEYWORD_GOR` | Mean (Average) | Calculate the average of a dataset. |
| `modhyok` | `TOKEN_KEYWORD_MODHYOK` | Median | Find the middle value in a sorted dataset. |
| `procholok` | `TOKEN_KEYWORD_PROCHOLOK` | Mode | Find the most frequent value in a dataset. |
| `shima` | `TOKEN_KEYWORD_SHIMA` | Range | Calculate the difference between max and min. |
| `bichyuti` | `TOKEN_KEYWORD_BICHYUTI` | Variance/Standard Deviation | Measure the spread of data. |
| `jogfol` | `TOKEN_KEYWORD_JOGFOL` | Sum | Calculate the total sum of elements. |
| `gonona` | `TOKEN_KEYWORD_GONONA` | Count/Length | Get the number of elements in a dataset. |

## Why these changes?
By adding these keywords, Banglang moves from being a general-purpose toy language to a **Domain-Specific Language (DSL)** for statistics. 

1.  **Readability:** Statistical formulas written in Banglang will now be very intuitive for Bengali-speaking students (e.g., `dekhao gor(numbers)`).
2.  **Specialization:** It fulfills the requirement of having a specialized compiler, similar to how SQL is specialized for databases.
3.  **Future-Proofing:** These tokens lay the groundwork for the parser to implement built-in mathematical functions that operate on arrays (`thala`).

## Example Usage (Conceptual)
```banglang
# Define a dataset
dhori thala shonkha marks = [85, 90, 78, 92, 88]

# Calculate statistics
dhori doshomic average = gor(marks)
dhori shonkha total = jogfol(marks)
dhori shonkha total_students = gonona(marks)

# Output results
dekhao("Average Marks: ")
dekhao(average)
```
