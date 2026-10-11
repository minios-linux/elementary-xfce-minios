# elementary-xfce-minios

## Project Description
`elementary-xfce-minios` is an icon theme designed for use in MiniOS. It is based on [elementary-xfce](https://github.com/shimmerproject/elementary-xfce).

## Dependencies
The following tools are required to build the project:
- `make`
- `dpkg-dev`
- `curl`

Ensure these tools are installed on your system before starting the build process.

## Build Instructions
1. Clone the repository (if not already done):
   ```bash
   git clone <repository URL>
   cd elementary-xfce-minios
   ```
2. Verify that all build dependencies are installed:
   ```bash
    make check-deps
    ```
    The command reports missing Debian `Build-Depends` but does not install them.
3. Build the project:
    ```bash
    make build
    ```
    The upstream `v0.23` release archive is stored unchanged as
    `build/elementary-xfce_0.23.orig.tar.gz`; all MiniOS changes are included
    in the Debian source package. All build artifacts will be located in the
    `build/` directory.

## Makefile Usage Examples
- **Build the project:**
  ```bash
  make build
  ```
- **Clean temporary files:**
  ```bash
  make clean-temp
  ```
- **Perform a full cleanup of build artifacts:**
  ```bash
  make clean
  ```
- **View available Makefile targets:**
  ```bash
  make help
  ```

## Additional Information
For more information about the project, refer to the documentation or the `Makefile`.
