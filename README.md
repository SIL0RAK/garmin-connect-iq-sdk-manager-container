# CIQ SDK Manager Environment

Container for running Garmin Connect IQ SDK Manager for Linux.

## Why this exists

Garmin provides Garmin Connect IQ SDK Manager which allows users to download various SDK's for various Garmin devices.
But SDK Manager for linux is requiring old deprecated libraries and it hard to lunch it on modern linux distro.

SDK manager can be downloaded from [here](https://developer.garmin.com/downloads/connect-iq/sdk-manager/connectiq-sdk-manager-linux.zip)

You can read more about how to use it [here](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/)

## Quick start

### Using this repository

1. Build image (runtime dependencies only):

   ```bash
   ./scripts/build-image.sh
   ```

2. Install SDK Manager files into `sdk-manager/`:

   Option A (recommended): use the helper script:

   ```bash
   ./scripts/download-sdk.sh
   ```

   Option B: use your own zip locally:

   ```bash
   unzip /path/to/connectiq-sdk-manager-linux.zip -d sdk-manager
   ```

3. Run SDK Manager:

   ```bash
   ./scripts/run-sdk-manager.sh
   ```

## Container runtime

Defaults to Docker. To use Podman:

```bash
CONTAINER_CLI=podman ./scripts/build-image.sh
CONTAINER_CLI=podman ./scripts/download-sdk.sh
CONTAINER_CLI=podman ./scripts/run-sdk-manager.sh
```

## Legal note

Verify Garmin licensing terms before redistributing SDK Manager artifacts or derivative images publicly.
