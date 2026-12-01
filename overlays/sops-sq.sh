#!/usr/bin/env bash
set -euo pipefail

mode=""
recipient=""

while (( $# )); do
    case "$1" in
        --encrypt)
            mode=encrypt
            ;;
        -d|--decrypt)
            mode=decrypt
            ;;
        -r|--recipient)
            recipient="$2"
            shift
            ;;
        --trusted-key|--homedir)
            shift
            ;;
        --no-default-recipient|--yes|-a|--armor|--no-encrypt-to)
            ;;
        *)
            echo "Unsupported argument: $1" >&2
            exit 1
            ;;
    esac
    shift
done

case "$mode" in
    encrypt)
        exec sq encrypt --without-signature --for "$recipient" -
        ;;
    decrypt)
        exec sq decrypt -
        ;;
    *)
        exit 1
        ;;
esac
