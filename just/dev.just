export TERM := 'xterm-256color'
dev_sshpass := 'sshpass -p admin'
ssh_run := "ssh -o PubkeyAuthentication=no -o StrictHostKeyChecking=no -l admin $(tart ip enjin-dev)"
dev_run := dev_sshpass + " " + ssh_run
get_disk_part := 'diskutil list | grep "Apple_APFS Container" | awk "{print \$NF}"'
get_recovery_part := 'diskutil list | grep "Apple_APFS_Recovery" | awk "{print \$NF}"'
get_disk := get_disk_part + ' | sed "s/s[0-9]*\$//"'

list:
    @just --list dev

setup with_local_nix='false':
    tart clone ghcr.io/cirruslabs/macos-tahoe-vanilla:latest enjin-dev
    tart set enjin-dev --disk-size 100
    @just dev::{{ if with_local_nix == 'true' { 'up-with-nix' } else { 'up' } }}
    @just dev::wait_until_ready
    @just dev::resize {{ with_local_nix }}

up:
    tart run --no-audio enjin-dev > /tmp/tart.log 2>&1 &

up-with-nix:
    tart run --no-audio --dir="nixflake:~/code/dotfiles/nix" enjin-dev > /tmp/tart.log 2>&1 &

stop:
    -tart stop enjin-dev

rm: stop
    -tart delete enjin-dev

[private]
resize with_local_nix='false':
    @{{ dev_run }} 'echo y | diskutil repairDisk $({{ get_disk }})'
    @{{ if with_local_nix == 'true' { "just dev::install_launch_daemon" } else { "echo 'skipping creating launch daemon'" } }}
    @echo "==============="
    @echo 'manual steps needed'
    @echo '----------------'
    @echo {{ ssh_run }}
    @echo '....................'
    @echo 'sudo csrutil disable'
    @echo 'sudo shutdown -r +2sec'
    @just dev::wait_for_user
    @echo "==============="
    @{{ dev_run }} 'diskutil eraseVolume "Free Space" free $({{ get_recovery_part }})'
    @{{ dev_run }} 'diskutil apfs resizeContainer $({{ get_disk_part }}) 0'
    @{{ if with_local_nix == 'true' { "just dev::mount_local_nix" } else { "echo 'skipping mount local nix'" } }}

[private]
mount_local_nix:
    @{{ dev_run }} 'mkdir -p ~/code/dotfiles'
    @{{ dev_run }} 'ln -shfF ~/mnt/nixflake ~/code/dotfiles/nix'
    @echo 'local nix mounted'

[private]
wait_until_ready:
    #!/usr/bin/env bash
    while true
    do
    	echo 'vm not ready...'
    	sleep 1
    	{{ dev_run }} 'exit 0' 2>/dev/null && break
    done

[private]
wait_for_user:
    #!/usr/bin/env bash
    read -p "press ENTER to continue..."

[private]
install_launch_daemon:
    #!/usr/bin/env bash
    echo "Installing LaunchDaemon for auto-mounting..."

    # Create the plist content
    PLIST_CONTENT='<?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
        <key>Label</key>
        <string>com.enjin.virtiofs-mount</string>
        <key>ProgramArguments</key>
        <array>
            <string>/bin/sh</string>
            <string>-c</string>
            <string>
                umount "/Volumes/My Shared Files" 2>/dev/null || true
                mkdir -p /Users/admin/mnt
                mount_virtiofs com.apple.virtio-fs.automount /Users/admin/mnt
            </string>
        </array>
        <key>RunAtLoad</key>
        <true/>
        <key>StandardErrorPath</key>
        <string>/tmp/virtiofs-mount.err</string>
        <key>StandardOutPath</key>
        <string>/tmp/virtiofs-mount.out</string>
    </dict>
    </plist>'

    # Write the plist to the VM
    echo "$PLIST_CONTENT" | {{ dev_run }} 'sudo tee /Library/LaunchDaemons/com.enjin.virtiofs-mount.plist > /dev/null'

    # Set permissions
    {{ dev_run }} 'sudo chown root:wheel /Library/LaunchDaemons/com.enjin.virtiofs-mount.plist'
    {{ dev_run }} 'sudo chmod 644 /Library/LaunchDaemons/com.enjin.virtiofs-mount.plist'

    # Load the daemon
    {{ dev_run }} 'sudo launchctl load /Library/LaunchDaemons/com.enjin.virtiofs-mount.plist'

    echo "LaunchDaemon installed and loaded"
