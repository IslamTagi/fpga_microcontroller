# Software Generation

Requirements:
- assembly instructions must be written under `RandomAccessMemory/programs/` in a `.asm` file

Steps:
1. Write assembly software in the appropriate folder

2. In powershell go to the  appropriate folder then run the assembler on the correct file

```bash
cd RandomAccessMemory/programs/
python py_assembler.py ./<asm_file>
```

3. In the `ReadOnlyMemory.v` file, update the initial block with the appropriate `.txt` file