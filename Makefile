.PHONY: all

all: src/asm/boot.o src/cpp/kernel.o isodir/boot/myos myos.iso

src/asm/boot.o: src/asm/boot.s
	echo "Assembling..."
	i686-elf-as src/asm/boot.s -o src/asm/boot.o

src/cpp/kernel.o: src/cpp/kernel.cpp
	echo "Compiling..."
	i686-elf-g++ -c src/cpp/kernel.cpp -o src/cpp/kernel.o -ffreestanding -O2 -Wall -Wextra -fno-exceptions -fno-rtti

isodir/boot/myos: src/asm/boot.o src/cpp/kernel.o
	echo "Linking"
	i686-elf-gcc -T src/linker.ld -o isodir/boot/myos -ffreestanding -O2 -nostdlib src/asm/boot.o src/cpp/kernel.o -lgcc

myos.iso: isodir/boot/grub/grub.cfg isodir/boot/myos
	echo "Setting up iso..."
	grub-mkrescue -o myos.iso isodir
