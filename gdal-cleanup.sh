#!/bin/bash
set -e

echo "🗑️  Removing existing GDAL installation..."

# Remove the active gdal-config file found in PATH
GDAL_CONFIG_PATH=$(command -v gdal-config 2>/dev/null || true)
if [ -n "$GDAL_CONFIG_PATH" ] && [ -f "$GDAL_CONFIG_PATH" ]; then
    echo "🗑️  Removing active gdal-config: $GDAL_CONFIG_PATH"
    sudo rm -f "$GDAL_CONFIG_PATH"
else
    echo "No active gdal-config found in PATH."
fi

# Purge apt-installed GDAL (e.g. from ubuntugis), which would clash with the
# source build. No -y: if anything is installed, apt lists what it will remove
# (including dependents) and asks first.
#
# Build dependencies (libproj-dev, libgeos-dev, libsqlite3-dev,
# libcurl4-openssl-dev) are deliberately left alone: gdal-install.sh installs
# them anyway, and purging libcurl4-openssl-dev also removes the Arrow/Parquet
# -dev packages. No autoremove either: after a release upgrade it would
# silently remove hundreds of unrelated packages.
for pkg in gdal-bin libgdal-dev; do
    if dpkg -s "$pkg" &>/dev/null; then
        sudo apt purge "$pkg"
    fi
done

# Remove manually installed GDAL files (if any)
sudo rm -rf /usr/local/bin/gdal* || true
sudo rm -rf /usr/local/lib/libgdal* || true
sudo rm -rf /usr/local/include/gdal || true
sudo rm -rf /usr/local/share/gdal || true

sudo ldconfig

echo "✅ GDAL cleanup complete."