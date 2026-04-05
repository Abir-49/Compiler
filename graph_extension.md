# Banglang-Graph: Graphics and Visualization Extensions

To further specialize the Banglang compiler, new keywords have been added for graphics and visualization. These keywords allow users to define shapes, points, and colors, paving the way for a built-in graphics library.

## New Graphics Keywords

| Keyword | Token Name | Meaning | Use Case |
| :--- | :--- | :--- | :--- |
| `chitra` | `TOKEN_KEYWORD_CHITRA` | Graph/Image | Define a canvas or a graph container. |
| `akao` | `TOKEN_KEYWORD_AKAO` | Draw | Command to render a shape. |
| `bindu` | `TOKEN_KEYWORD_BINDU` | Point | Define a coordinate (x, y). |
| `rekha` | `TOKEN_KEYWORD_REKHA` | Line | Define a line between two points. |
| `borgo` | `TOKEN_KEYWORD_BORGO` | Square | Define a square shape. |
| `britto` | `TOKEN_KEYWORD_BRITTO` | Circle | Define a circle shape. |
| `ayoto` | `TOKEN_KEYWORD_AYOTO` | Rectangle | Define a rectangle shape. |
| `rong` | `TOKEN_KEYWORD_RONG` | Color | Define the fill or stroke color. |

## Why these changes?
Adding graphics support makes Banglang a more versatile tool for education and creative coding.

1.  **Visual Learning:** Students can see the results of their logic through shapes and graphs.
2.  **Specialization:** Extends the compiler's reach into the "Creative Coding" and "Data Visualization" domains.
3.  **Intuitive Syntax:** Using Bengali words for geometric shapes makes it highly accessible.

## Example Usage (Conceptual)
```banglang
# Create a new graph/canvas
dhori chitra myCanvas = chitra(500, 500)

# Draw a red circle
dhori rong red = "red"
akao britto(bindu(250, 250), 50, red)

# Draw a blue rectangle
akao ayoto(bindu(10, 10), bindu(100, 100), "blue")
```
