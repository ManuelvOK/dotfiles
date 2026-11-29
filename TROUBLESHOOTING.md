# Troubleshooting

Recipes for when parts of the setup are broken. Keep them short and tested.

## Network without the GUI

### NetworkManager works, X or dwm is broken

Switch to a text console (Ctrl+Alt+F2), log in and run:

    nmtui

Choose "Activate a connection" and pick the network. Saved networks and
passwords work as usual. `nmcli device wifi list` and
`nmcli device wifi connect <SSID> --ask` do the same without menus.

### NetworkManager itself is broken

Stop it, so it does not fight over the interfaces:

    sudo systemctl stop NetworkManager

Wi-Fi (interface `wlp4s0`, check with `ip -br link`):

    rfkill unblock wifi
    wpa_passphrase '<SSID>' | sudo tee /root/wpa.conf >/dev/null
    sudo wpa_supplicant -B -i wlp4s0 -c /root/wpa.conf
    sudo dhcpcd wlp4s0

`wpa_passphrase` reads the password from stdin when it is not given as an
argument, so it does not end up in the shell history.

Cable (interface `enp2s0`, or the dock's `enp5s0f3u1u2`):

    sudo dhcpcd enp2s0

Check with `ip -br addr` and `ping archlinux.org`.

Back to normal:

    sudo pkill wpa_supplicant
    sudo dhcpcd -k
    sudo rm /root/wpa.conf
    sudo systemctl start NetworkManager

Last resort: the Arch install ISO boots with `iwctl` for Wi-Fi.
