# DigilogVC Sileo repository

Flat APT repository for Sileo, Zebra and compatible jailbreak package managers.

## Publish with GitHub Pages

1. Create a public GitHub repository and upload everything in this directory.
2. In **Settings → Pages → Build and deployment**, choose **GitHub Actions**.
3. Push to `main` and wait for the `Build and publish Sileo repo` workflow.
4. Add the Pages URL in Sileo, for example `https://YOUR_USERNAME.github.io/YOUR_REPOSITORY/`.

The source URL must end with `/`.

## Add or update a package

1. Copy the `.deb` file into `pool/`. Keep only the package versions that should remain downloadable.
2. Commit and push. GitHub Actions regenerates `Packages`, its compressed variants, and `Release`.
3. Increase the package's `Version` field before publishing an update; otherwise APT will not offer it as an upgrade.

To build locally on Debian, Ubuntu, WSL or macOS with the required APT tools:

```bash
./build-repo.sh
./scripts/verify-repo.sh
```

Repository identity and supported architectures are in `repo.conf`.

## Optional signing

This scaffold publishes an unsigned `Release`, which Sileo can consume when the user explicitly adds the source. For stronger authenticity, create an offline GPG key and publish both `InRelease` and `Release.gpg`; do not commit the private key to this repository.
