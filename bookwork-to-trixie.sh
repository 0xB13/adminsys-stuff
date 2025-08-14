#!/bin/bash

warning() {
echo "[*] READ THIS BEFORE CONTINUING AND READ THE SCRIPT BEFORE EXECUTING IT!
I AM NOT RESPONSIBLE IF YOUR SYSTEM BREAKS.
https://www.debian.org/releases/trixie/release-notes/upgrading.en.html"
}

upgrade() {
read -r -p "Do you want to proceed with the upgrade? [y/N] " response1
case "$response1" in
    [yY][eE][sS]|[yY])
	echo "[*] Updating APT sources"
	apt update
	echo "[*] Running upgrade without new packages. Read the changelog!"
	apt upgrade --without-new-pkgs
	read -r -p "[*] Last chance, we proceed with the full upgrade now. [y/N] " response2
	case "$response2" in
	    [yY][eE][sS]|[yY])
		apt upgrade
		echo "[*] If you didn't get any errors, you can reboot now."
        	;;
    	     *)
        	echo "Aborting full upgrade."
		exit 1
		;;
	esac
        ;;
    *)
        echo "Aborting upgrade."
	exit 1
	;;
esac
}

update() {
echo "[*] Making sure we are up-to-date..."
apt update && apt upgrade
cp /etc/apt/sources.list /etc/apt/BACKUP-sources-list
echo "[*] Old sources.list backed up as BACKUP-sources-list"
sudo sed -i 's/bookworm/trixie/g' /etc/apt/sources.list
echo "[*] Copying sources.list into debian.sources, new format for Deb13"
cp /etc/apt/sources.list /etc/apt/debian.sources
echo "Ready for upgrade."
}


prepare_upgrade () {
echo "[*] Saving files"
dpkg --get-selections '*' > dpkg-selections
tar cvzf serv1_backup_$(date +%F).tar.gz dpkg-selections /etc/ /var/lib/dpkg /var/lib/apt/extended_states

echo "[*] Listing obsolete packages - you may want to delete them."
apt list '~o'

echo "[*] Listing non-debian packages"
apt list '?narrow(?installed, ?not(?origin(Debian)))'

echo "[*] Checking for leftovers"
find /etc -name '*.dpkg-*' -o -name '*.ucf-*' -o -name '*.merge-error'

echo "[*] Running dpkg --audit"
dpkg --audit

echo "[*] Showing packages on hold"
apt-mark showhold

echo "[*] Copying /etc/apt/sources.list to new format, debian.source"
cp /etc/apt/sources.list /etc/apt/debian.sources

echo "[*] Listing stuff in sources.list.d/"
ls /etc/apt/sources.list.d/
}

warning
prepare_upgrade

echo "[!!] WE START MAKING BREAKING CHANGES HERE!!"
read -r -p "Do you want to proceed with the upgrade? [y/N] " response3
case "$response3" in
    [yY][eE][sS]|[yY])
	update
	upgrade
        ;;
    *)
        echo "Aborting update."
	exit 1
	;;
esac
