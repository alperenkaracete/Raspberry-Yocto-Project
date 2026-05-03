# **Project Description**

This project involves building custom image for RaspberryPi device and implementation (in C++) of custom microservices to be able to monitor Modbus TCP devices. Following areas will be used:

1. Yocto Project
1. C++ Programming
1. MicroService Architecture
1. Communication Protocols(Modbus RTU)
1. Web Server(nginx)
1. React

RaspberryPi will be connected to one Modbus slave which can be a simple device within 3-4 modbus data point(e.g. speed, voltage, power).

The latest product must show the values which are simulated in modbus slave on the frontend page of RaspberryPi embedded linux which is a custom image designed by us.


# **Used Hardware Specifications**

1. *RaspberryPi 4 Model B*

    A versatile single-board computer used as the main controller for running the custom Linux image and hosting the microservices.


# **How to Deploy Image to Hardware**

After completing the build process bitbake will generate the rpi-test-image-raspberrypi4-64.wic.bz2 file at tmp/deploy/images/raspberrypi4-64/ directory. The WIC file can be directly flash to SD Card or eMMC:

1. Extract the WIC file:

        cd tmp/deploy/images/raspberrypi4-64
        bzip2 -d -f rpi-test-image-raspberrypi4-64.wic.bz2

1. Dump image to the SD Card via balenaEtcher.
1. Plug the flashed SD Card to a Raspberry Pi 4 board, and power it on.


# **Troubleshooting**

Note: Following errors are occured in WSL-Ubuntu-22.04 version that we use.

## **Error#1**
**_ERROR_**  
    
    OE-core's config sanity checker detected a potential misconfiguration.
    Either fix the cause of this error or at your own risk disable the checker (see sanity.conf).
    Following is the list of potential problems / advisories:
    Your system needs to support the en_US.UTF-8 locale.

**_SOLUTION_**

You can check the installed locales on your system by running the following command in your terminal:

    locale -a

If en_US.UTF-8 is not listed, you need to generate it. Here's how you can do that:
*       sudo nano /etc/locale.gen
* Find "en_US.UTF-8", uncomment it.

* Save with "ctrl+o" and "enter", close with "ctrl+x"
*       sudo locale-gen
*       sudo update-locale

## **Error#2**
**_ERROR_** 
    
    c++: fatal error: Killed signal terminated program cc1plus

**_SOLUTION_**

Increasing the size of your swap partition might help in resolving the issue.

Also, try to reduce the number of core used. By using make -j4.

* Increasing the size of swap partition
    ```
    sudo fallocate -l 8G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile
    ```

* Reduce #of cores used(you should modify/addlast to the conf/local.conf file):
    ```
    BB_NUMBER_THREADS ?= "4"
    PARALLEL_MAKE ?= "-j 4"
    ```

## **Error#3**
**_ERROR_**

    NOTE: Reconnecting to bitbake server...
    NOTE: Previous bitbake instance shutting down?, waiting to retry...

**_SOLUTION_**

There is a BitBake server running in the background. You can either wait for it to finish or manually terminate the process.
    
    ps aux | grep bitbake
    kill -9 <PID>

## **Error#4**
**_ERROR_**

    ...do_fetch: Bitbake Fetcher Error: FetchError('Unable to fetch URL from any source.', 'git://github.com/...

**_SOLUTION_**

* Increase buffer

        git config --global http.postBuffer 52428800

* Try cleaning the tmp and sstate-cache directories and then try again. 

        bitbake -c cleanall <image-name>
        bitbake -c cleansstate <image-name>
        bitbake <image-name>

* Rebuild desperately :sweat_smile:

## **Error#5**
**_ERROR_**

    getting this error : E: Unable to locate package pylint3

**_SOLUTION_**

You can modify your command to install pylint instead of pylint3:

    sudo apt install gawk wget git diffstat unzip texinfo gcc build-essential chrpath socat cpio python3 python3-pip python3-pexpect xz-utils debianutils iputils-ping python3-git python3-jinja2 libegl1-mesa libsdl1.2-dev pylint xterm python3-subunit mesa-common-dev zstd liblz4-tool


## **Error#6**
**_ERROR_**

    kbd-2.2.0-r0 do_compile: oe_runmake failed

**_SOLUTION_**

    bitbake -c clean kbd
    bitbake kbd
    bitbake <image-name>