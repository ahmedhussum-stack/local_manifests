#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y \
  bc bison build-essential ccache curl flex g++-multilib gcc-multilib \
  git git-lfs gnupg gperf imagemagick lib32ncurses-dev lib32readline-dev \
  lib32z1-dev liblz4-tool libncurses5 libncurses5-dev libtinfo5 \
  libsdl1.2-dev libssl-dev libxml2 libxml2-utils lzop pngcrush rsync \
  schedtool squashfs-tools xsltproc zip zlib1g-dev unzip python3 wget \
  ca-certificates openjdk-8-jdk libffi-dev libbz2-dev libreadline-dev \
  libsqlite3-dev

sudo sed -i -e 's/ TLSv1,//' -e 's/ TLSv1.1,//' \
  /etc/java-8-openjdk/security/java.security || true

wget -q https://www.python.org/ftp/python/2.7.18/Python-2.7.18.tgz
tar -xzf Python-2.7.18.tgz
cd Python-2.7.18
./configure --prefix=/usr/local CFLAGS="-std=gnu89 -Wno-implicit-function-declaration"
make -j"$(nproc)"
sudo make altinstall
sudo ln -sf /usr/local/bin/python2.7 /usr/local/bin/python
cd ..
rm -rf Python-2.7.18 Python-2.7.18.tgz
python --version

curl -sSL https://storage.googleapis.com/git-repo-downloads/repo | sudo tee /usr/local/bin/repo > /dev/null
sudo chmod a+rx /usr/local/bin/repo
