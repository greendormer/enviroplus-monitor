# sudo systemctl restart airquality_server

echo "==> Setting up air quality systemd service…"

# install depednecies from pimoroni/enviroplus-python
# this is an interactive install
#  this will create a python virtual environment at ~/.virtualenvs/pimoroni/
git clone https://github.com/pimoroni/enviroplus-python $HOME/enviroplus-python
cd $HOME/enviroplus-python
bash $HOME/enviroplus-python/install.sh -f

# SPI0 claims GPIO 9 (MISO), which the screen library asks for as its
# data/command pin, so on a Raspberry Pi 5 the service stops at start with
# "ValueError: (22, 'Invalid argument')", even with the screen turned off in
# config.json. The screen only receives, so leave MISO unclaimed.
CONFIG_TXT=/boot/firmware/config.txt
[ -f "$CONFIG_TXT" ] || CONFIG_TXT=/boot/config.txt
SPI_LINE="dtoverlay=spi0-2cs,no_miso"
if ! grep -qxF "$SPI_LINE" "$CONFIG_TXT"; then
  printf "\n[all]\n%s\n" "$SPI_LINE" | sudo tee -a "$CONFIG_TXT" > /dev/null
fi

sudo mkdir -p /var/lib/airquality/
sudo cp -rp $HOME/enviroplus-monitor/* /var/lib/airquality/ 

sudo $HOME/.virtualenvs/pimoroni/bin/python -m pip install -r /var/lib/airquality/requirements.txt

echo \
  "# /etc/systemd/system/airquality_server.service
# to run: sudo systemctl stop/start/restart/enable/disable airquality_server

[Unit]
Description=airQualityDaemon
After=network.target rc-local.service

[Service]
Restart=always
WorkingDirectory=/var/lib/airquality/
ExecStart=sudo $HOME/.virtualenvs/pimoroni/bin/python enviro.py

[Install]
WantedBy=multi-user.target" | \
  sudo tee /etc/systemd/system/airquality_server.service > /dev/null
sudo chmod 644 /etc/systemd/system/airquality_server.service

sudo systemctl daemon-reload

sudo systemctl start airquality_server
sudo systemctl enable airquality_server

printf "Reboot is required to complete the installation.\n"
answer=""
read -r -p "Would you like to reboot now? [y|N] " answer < /dev/tty || true
if [[ "$answer" =~ ^[Yy] ]]; then
  printf "Rebooting system now.\n"
  sudo shutdown -r +1 "System is rebooting to finalize airquality_server setup"
  printf "\n"
else
  printf "Reboot skipped. You will need to manually reboot this device to finalize airquality_server setup.\nExitting...\n"
fi
