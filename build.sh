#!/bin/bash

# Array of required packages
REQUIRED_PACKAGES=(
    gawk wget git diffstat unzip texinfo gcc build-essential chrpath socat cpio
    python3 python3-pip python3-pexpect xz-utils debianutils iputils-ping
    python3-git python3-jinja2 python3-subunit zstd liblz4-tool file locales libacl1
)

# Function to print help message
print_help() {
    echo "Usage: $0 {help|clean|clone|fetch|image|bundle|sdk}"
    echo
    echo "Commands:"
    echo "  help    - Print the help message"
    echo "  clean   - Remove the build directory"
    echo "  clone   - Clone all external repositories/layers"
    echo "  fetch   - Fetch all required layers and sources for the build"
    echo "  image   - Build the image and unzip the .wic file"
    echo "  bundle  - Build the bundle file (.raucb)"
    echo "  sdk     - Create an sdk file"
}

# Function to clean the build directory
clean() {
    echo "Cleaning build directory..."
    rm -rf ./build
    echo "Build directory removed."
}

# Function to clone all external repositories/layers
clone() {
    echo "Cloning the meta-rpi-modbus-gw repository..."
    git clone git@github.com:bosphorusiss/meta-rpi-modbus-gw.git
    echo "Cloning the yocto repository..."
    git clone git://git.yoctoproject.org/poky
    echo "Cloning the openembedded repository..."
    git clone git://git.openembedded.org/meta-openembedded -b kirkstone
    echo "Cloning the raspberrypi repository..."
    git clone git://git.yoctoproject.org/meta-raspberrypi -b kirkstone
    echo "Cloning the rauc repository..."
    git clone -b kirkstone https://github.com/rauc/meta-rauc.git
    echo "Cloning the rauc community repository..."
    git clone -b kirkstone https://github.com/leon-anavi/meta-rauc-community.git
    cd ./poky
    git checkout -b kirkstone origin/kirkstone
}

# Function to copy conf files inside the build folder
copy_conf_files() {
    cp ../conf/bblayers.conf conf/bblayers.conf
    cp ../conf/local.conf conf/local.conf
}

# Function to remove conf files inside the build folder
remove_conf_files() {
    rm -rf conf/bblayers.conf
    rm -rf conf/local.conf
}

# Function to fetch all required layers and sources for the build
fetch() {
    mkdir -p build/conf
    source poky/oe-init-build-env build
    copy_conf_files
    if bitbake rpi-test-image --runall=fetch; then
        echo "Fetch command executed."
    else
        echo "Fetch command failed."
    fi
    remove_conf_files
}

# Function to check the required packages for build and give error for missing packages
check_required_packages() {
    MISSING_PACKAGES=()
    for package in "${REQUIRED_PACKAGES[@]}"; do
      if ! apt list --installed 2>/dev/null | grep -q "^$package/"; then
            MISSING_PACKAGES+=("$package")
      fi
    done

    if [ ${#MISSING_PACKAGES[@]} -ne 0 ]; then
        echo "Error: The following packages are not installed:"
        for package in "${MISSING_PACKAGES[@]}"; do
            echo "  - $package"
        done
        echo "Please install the missing packages and try again."
        exit 1
    else
        echo "All required packages are installed."
    fi

}

# Function to check and configure locale settings
check_and_configure_locale() {
    if ! locale -a | grep -q "en_US.UTF-8"; then
        echo "en_US.UTF-8 locale not found. Configuring it now..."
        sudo cp /etc/locale.gen /etc/locale.gen.bak
        sudo sed -i '/^#.*en_US.UTF-8/s/^#//' /etc/locale.gen
        sudo locale-gen
        sudo update-locale
        echo "Locale en_US.UTF-8 has been configured and generated."
    else
        echo "Locale en_US.UTF-8 is already available."
    fi
}

# Function to build the image and unzip the .wic file
build_image() {
    check_and_configure_locale
    source poky/oe-init-build-env build
    copy_conf_files
    echo "Building image..."
    if bitbake rpi-test-image; then
        echo "Image build successful."
        cd ./tmp/deploy/images/raspberrypi4-64
        if bzip2 -d -f rpi-test-image-raspberrypi4-64.wic.bz2 2>/dev/null; then
                echo "Image has been successfully built and uncompressed."
        else
                echo "The .wic file already exists. Skipping decompression."
        fi
    else
    echo "Image build failed."
    fi
    remove_conf_files
}

# Function for the bundle command
bundle() {
    source poky/oe-init-build-env build
    copy_conf_files
    bitbake update-bundle
    echo "Bundle is updated."
    remove_conf_files
}

sdk() {
    source poky/oe-init-build-env build
    copy_conf_files
    bitbake -k -c populate_sdk rpi-test-image
    echo "The SDK has been created."
    echo "Run this command to extract the SDK file -> "bash ./tmp/deploy/sdk/*.sh""
    remove_conf_files
}

# Main script logic
case "$1" in
    help)
        print_help
        ;;
    clean)
        clean
        ;;
    clone)
        clone
        ;;
    fetch)
        fetch
        ;;
    image)
        check_required_packages
        build_image
        ;;
    bundle)
        bundle
        ;;
    sdk)
        sdk
        ;;  
    *)
        if [ -z "$1" ]; then
            print_help
        else
            echo "Invalid command: $1"
            print_help
        fi
        ;;
esac