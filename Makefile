# --- BUILD ---

vendor/openlibm/libopenlibm.a :
	$(MAKE) -C vendor/openlibm USECLANG=1
	rm vendor/openlibm/libopenlibm.so*

build/x64.o : src/x64.s
	mkdir -p build
	clang -target x86_64-unknown-none-elf -c src/x64.s -o build/x64.o

.PHONY : build
build : vendor/openlibm/libopenlibm.a build/x64.o
	fireball build

vendor/limine-binary/limine :
	$(MAKE) -C vendor/limine-binary limine

.PHONY : iso
iso : build vendor/limine-binary/limine
	mkdir -p iso/boot/limine

	cp limine.conf vendor/limine-binary/limine-bios.sys vendor/limine-binary/limine-bios-cd.bin vendor/limine-binary/limine-uefi-cd.bin iso/boot/limine
	cp build/linux-amd64/debug/cosmos/cosmos iso/boot

	xorriso -as mkisofs -b boot/limine/limine-bios-cd.bin -no-emul-boot -boot-load-size 4 -boot-info-table --efi-boot boot/limine/limine-uefi-cd.bin -efi-boot-part --efi-boot-image --protective-msdos-label iso -o cosmos-os.iso

	./vendor/limine-binary/limine bios-install cosmos-os.iso

# --- RUN ---

QEMU_ARGS = -drive id=disk,file=cosmos-os.iso,format=raw,if=none -device ide-hd,drive=disk

.PHONY : run
run : iso
	qemu-system-x86_64 $(QEMU_ARGS) -accel kvm

.PHONY : safe
safe : iso
	qemu-system-x86_64 $(QEMU_ARGS) -no-reboot -no-shutdown -d int

.PHONY : debug
debug : iso
	qemu-system-x86_64 $(QEMU_ARGS) -s -S
