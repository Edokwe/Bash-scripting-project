#!/bin/bash
# universal_installer.sh — installs packages on any Linux distro
if [ $# -eq 0 ]; then
    echo "Usage: ./universal_installer.sh package1 package2 ..."
    exit 1
fi
cat /etc/os-release
source /etc/os-release
distro=$ID
echo "Detected distro: $distro"
case "$distro" in
    ubuntu|debian)
        pm="apt"
        ;;
    centos|rhel|fedora)
        pm="dnf"
        ;;
    *)
        echo "Sorry, $distro is not supported yet."
        exit 1
        ;;
esac

echo "Using package manager: $pm"
for pkg in "$@"; do
    name="$pkg"

    # --- Name translation: same software, different name per distro ---
    if [ "$pkg" = "apache" ]; then
        if [ "$pm" = "apt" ]; then
            name="apache2"
            name="httpd"
        fi

    # --- Skip check: is it already installed? ---
    which "$name" > /dev/null
    if [ $? -eq 0 ]; then
        echo "✔ $name is already installed — skipping"
    else
        echo "Installing $name ..."
        sudo $pm install -y "$name"
        if [ $? -eq 0 ]; then
            echo "✔ $name installed successfully"
        else
            echo "✘ $name failed to install"
        fi
    fi
done

echo "All done!"
exit 0 



