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
    @just dev::resize

up:
    tart run --no-audio enjin-dev > /tmp/tart.log 2>&1 &

up-with-nix:
    tart run --no-audio --dir="nixflake:~/code/dotfiles/nix" enjin-dev > /tmp/tart.log 2>&1 &

stop:
    -tart stop enjin-dev

rm: stop
    -tart delete enjin-dev

[private]
resize:
    @{{ dev_run }} 'echo y | diskutil repairDisk $({{ get_disk }})'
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
