# Versions
---------

## Unversioned Changes
- Extract SDK file command has been removed from build.sh.
- Install commands for recipes and libraries have been removed.

## 1.1.1 21.08.2024

- rpi-test-image is used instead of core-image-minimal.
- unzip error is fixed.

## 1.1.0 08.08.2024

- build.sh file modified and build sdk option added.
- New recipe helloworld install command have been added to local.conf.

## 1.0.0 29.07.2024

- build.sh file have been created for automating image building  process.  
- The build script takes 6 arguments.
- bblayers.conf and local.conf files have been added.
- README.md file created.
- rauc install command have been added to local.conf.
- rauc and systemd configurations have been added to local.conf
- meta-rpi-modbus-gw have been added to bblayer.conf for new layer.