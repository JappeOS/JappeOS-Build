#!/usr/bin/env bash

set -euo pipefail

echo "[customize_airootfs.sh] Applying systemd service presets"
systemctl --root=/ preset-all

echo "[customize_airootfs.sh] Setting default target to graphical.target"
ln -sf /usr/lib/systemd/system/graphical.target /etc/systemd/system/default.target

#echo "[customize_airootfs.sh] Setting Plymouth theme"
#plymouth-set-default-theme bgrt
#mkinitcpio -P

echo "[customize_airootfs.sh] Setting permissions"
chmod -R 755 /jappeos
chmod -R 0440 /etc/sudoers.d

echo "[customize_airootfs.sh] Writing /etc/group"
# Add jos-greeter to groups, creating them if they don't exist
for group in seat video render input; do
    if grep -q "^${group}:" /etc/group; then
        # Group exists — append jos-greeter to it
        gpasswd -a jos-greeter "$group"
    else
        # Group doesn't exist — create it with the right GID
        case "$group" in
            seat)  groupadd -g 972 seat  ;;
            video) groupadd -g 985 video ;;
            render) groupadd -g 989 render ;;
            input) groupadd -g 970 input ;;
        esac
        gpasswd -a jos-greeter "$group"
    fi
done

# TODO: REMOVE
#echo "[customize_airootfs.sh] Configuring late services"
#LATE_SERVICES_FILE="/root/late_services.list"
#
## Ensure file exists
#if [ ! -f "$LATE_SERVICES_FILE" ]; then
#    echo "[customize_airootfs.sh] Late services file not found: $LATE_SERVICES_FILE"
#    exit 0
#fi
#
#while IFS= read -r service; do
#    # Trim whitespace
#    service="$(echo "$service" | tr -d '[:space:]')"
#
#    # Skip empty or comment lines
#    [ -z "$service" ] && continue
#    [[ "$service" == \#* ]] && continue
#
#    # Create override directory and file
#    override_dir="/etc/systemd/system/${service}.d"
#    mkdir -p "$override_dir"
#
#    cat > "${override_dir}/delay.conf" <<EOF
#[Unit]
#After=late-system.target
#
#[Install]
#WantedBy=late-system.target
#EOF
#
#done < "$LATE_SERVICES_FILE"
