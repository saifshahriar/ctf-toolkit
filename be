#!/usr/bin/env python3

import base64
import re
import sys

# ---------------- rich detection ---------------- #

try:
    from rich import print as rprint

    RICH = True
except ImportError:
    RICH = False


# ---------------- ANSI fallback ---------------- #


class Color:
    RESET = "\033[0m"
    RED = "\033[31m"
    GREEN = "\033[32m"
    YELLOW = "\033[33m"
    BLUE = "\033[34m"


def cprint(msg, style=None):
    if RICH:
        if style:
            rprint(f"[{style}]{msg}[/{style}]")
        else:
            rprint(msg)
    else:
        color_map = {
            "red": Color.RED,
            "green": Color.GREEN,
            "yellow": Color.YELLOW,
            "blue": Color.BLUE,
        }

        if style in color_map:
            print(f"{color_map[style]}{msg}{Color.RESET}")
        else:
            print(msg)


def cgprint(msg):
    cprint(f"{msg}", "green")


def ok(msg):
    cprint(f"[+] {msg}", "green")


def err(msg):
    cprint(f"[-] {msg}", "red")


def info(msg):
    cprint(f"[*] {msg}", "blue")


# ---------------- parsing ---------------- #


def parse_input(s: str) -> int:
    s = s.strip().lower()

    match = re.search(r"0x[0-9a-f]+", s)
    if match:
        return int(match.group(), 16)

    if s.startswith("0x"):
        return int(s, 16)

    return int(s)


def decode_int(n: int, endian: str) -> str:
    byte_len = (n.bit_length() + 7) // 8 or 1
    data = n.to_bytes(byte_len, byteorder=endian)

    try:
        return data.decode()
    except:
        return str(data)


# ---------------- features ---------------- #


def big_endian():
    n = parse_input(input("Enter value: "))
    ok("Decoding big-endian")
    cgprint(decode_int(n, "big")[::-1])


def little_endian():
    n = parse_input(input("Enter value: "))
    ok("Decoding little-endian")
    print(decode_int(n, "little"))


def xor_decode():
    data = input("Enter hex string (0x.. or raw hex): ").strip()
    key = int(input("Enter XOR key (int or hex): ").strip(), 0)

    if data.startswith("0x"):
        data = data[2:]

    if len(data) % 2:
        err("Invalid hex input")
        return

    raw = bytes.fromhex(data)
    out = bytes([b ^ key for b in raw])

    ok("XOR decoded result")

    try:
        print(out.decode())
    except:
        print(out)


def base64_decode():
    data = input("Enter base64 string: ").strip()

    try:
        decoded = base64.b64decode(data)
        ok("Base64 decoded result")
        print(decoded.decode())
    except:
        err("Decode failed")
        print(decoded)


def elf_string_dump():
    path = input("Enter binary file path: ").strip()

    try:
        with open(path, "rb") as f:
            raw = f.read()
    except:
        print("Cannot open file")
        return

    result = ""
    current = ""

    for b in raw:
        if 32 <= b <= 126:
            current += chr(b)
        else:
            if len(current) >= 4:
                result += current + "\n"
            current = ""

    if len(current) >= 4:
        result += current + "\n"

    print(result if result else "No strings found")


def quit_program():
    info("Exiting...")
    sys.exit(0)


# ---------------- menu ---------------- #

MENU = {
    "1": ("Big-endian decode", big_endian),
    "2": ("Little-endian decode", little_endian),
    "3": ("XOR decode", xor_decode),
    "4": ("Base64 decode", base64_decode),
    "5": ("ELF string dump", elf_string_dump),
    "q": ("Quit", quit_program),
}


def banner():
    print("""
#####################################################
###          Binary Exploitation Toolkit          ###
###                     ~ saifshahriar            ###
#####################################################
""")


def show_menu():
    for k, (name, _) in MENU.items():
        if k != "q":
            print(f"[{k}] {name}")
    print("[q] Quit\n")


def main():
    banner()

    while True:
        show_menu()
        choice = input("Choose mode: ").strip().lower()

        action = MENU.get(choice)

        if action:
            action[1]()
            print("----------\n")
        else:
            err("Invalid option\n")


if __name__ == "__main__":
    main()
