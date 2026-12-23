#!/usr/bin/env bash
# Puts a script in the place of the emulator that starts it as asked, and keeps
# what it says and how it ends in the file $1.
set -eu
folder="$ANDROID_HOME/emulator"
mv "$folder/emulator" "$folder/emulator.real"
cat > "$folder/emulator" <<END
#!/usr/bin/env bash
"$folder/emulator.real" "\$@" > >(tee -a "$1") 2> >(tee -a "$1" >&2)
echo "The emulator ended with code \$? at \$(date +%T)" >> "$1"
END
chmod +x "$folder/emulator"
# The kernel then names a program that ends by a fatal signal.
sudo sysctl -w kernel.print-fatal-signals=1
