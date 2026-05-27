# ENWYNDOS_BOOT

Stage 1 bootloader for the EnwynDOS operating system.

## Building

The `nasm` assembler is required to build the project.

```bash
make
```

The build process will produce `boot.bin`, which is the first sector image.

## Installation

To write the bootloader to a floppy disk (or its image), use the `dd` command:

```bash
dd if=build/boot.bin of=disk.img bs=512 count=1 conv=notrunc
```

## License

This project is licensed under the **GPL-3.0-or-later**. See the [LICENSE](LICENSE) file for details.

## Authors

- **AnmiTaliDev <anmitalidev@nuros.org>**
