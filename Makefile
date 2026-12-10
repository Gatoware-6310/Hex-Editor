
ASM      := nasm
LD       := ld
ASMFLAGS := -f elf64 -g -F dwarf
LDFLAGS  :=

TARGET := editor
SRC    := editor.asm
OBJ    := $(SRC:.asm=.o)

.PHONY: all run debug clean

all: $(TARGET)

$(TARGET): $(OBJ)
	$(LD) $(LDFLAGS) -o $@ $^

%.o: %.asm
	$(ASM) $(ASMFLAGS) -o $@ $<

run: $(TARGET)
	./$(TARGET)

debug: $(TARGET)
	gdb ./$(TARGET)

clean:
	rm -f $(OBJ) $(TARGET)
