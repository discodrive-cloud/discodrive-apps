package fullsync

import (
	"fmt"

	"golang.org/x/sys/unix"
)

// identity names a folder by its filesystem and inode. The filesystem is named by
// statfs's f_fsid, not st_dev: a btrfs subvolume gets an anonymous device number at
// each boot, and a key holding it made every reboot look like a new folder. f_fsid is
// derived from the filesystem UUID (and the subvolume on btrfs), so it stays the same.
// A filesystem without one falls back to the device number.
func identity(path string) (string, error) {
	var st unix.Stat_t
	if err := unix.Stat(path, &st); err != nil {
		return "", err
	}
	var fs unix.Statfs_t
	if err := unix.Statfs(path, &fs); err != nil {
		return "", err
	}
	if fs.Fsid.Val == [2]int32{} {
		return fmt.Sprintf("%d:%d", st.Dev, st.Ino), nil
	}
	return fmt.Sprintf("fs%08x%08x:%d", uint32(fs.Fsid.Val[0]), uint32(fs.Fsid.Val[1]), st.Ino), nil
}

// legacyAnonDevices bounds the anonymous device numbers tried when looking for state
// written under the old "dev:ino" identity.
const legacyAnonDevices = 1 << 16

// legacyIdentities lists the "dev:ino" identities the folder may have had before
// identity stopped using st_dev: its current device number, and the anonymous ones
// (major 0) a btrfs subvolume is given at other boots.
func legacyIdentities(path string) []string {
	var st unix.Stat_t
	if unix.Stat(path, &st) != nil {
		return nil
	}
	ids := make([]string, 0, legacyAnonDevices+1)
	ids = append(ids, fmt.Sprintf("%d:%d", st.Dev, st.Ino))
	for minor := uint32(0); minor < legacyAnonDevices; minor++ {
		if dev := unix.Mkdev(0, minor); dev != st.Dev {
			ids = append(ids, fmt.Sprintf("%d:%d", dev, st.Ino))
		}
	}
	return ids
}
