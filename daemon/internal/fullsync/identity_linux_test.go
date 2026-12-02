package fullsync

import (
	"fmt"
	"slices"
	"testing"

	"golang.org/x/sys/unix"
)

// The device number of a btrfs subvolume is assigned anew at each boot, so it must not
// be part of the identity that keys the mirror's state.
func TestLinuxIdentityIgnoresDeviceNumber(t *testing.T) {
	root := t.TempDir()
	var st unix.Stat_t
	if err := unix.Stat(root, &st); err != nil {
		t.Fatal(err)
	}
	var fs unix.Statfs_t
	if err := unix.Statfs(root, &fs); err != nil {
		t.Fatal(err)
	}
	id, err := identity(root)
	if err != nil {
		t.Fatal(err)
	}
	want := fmt.Sprintf("fs%08x%08x:%d", uint32(fs.Fsid.Val[0]), uint32(fs.Fsid.Val[1]), st.Ino)
	if fs.Fsid.Val == [2]int32{} {
		want = fmt.Sprintf("%d:%d", st.Dev, st.Ino)
	}
	if id != want {
		t.Fatalf("identity %q, want %q", id, want)
	}
}

// Old state was keyed by "dev:ino"; the candidates cover the current device number and
// the anonymous device numbers a btrfs subvolume gets at other boots.
func TestLinuxLegacyIdentitiesCoverOtherBoots(t *testing.T) {
	root := t.TempDir()
	var st unix.Stat_t
	if err := unix.Stat(root, &st); err != nil {
		t.Fatal(err)
	}
	ids := legacyIdentities(root)
	for _, dev := range []uint64{st.Dev, unix.Mkdev(0, 56), unix.Mkdev(0, 58), unix.Mkdev(0, 300)} {
		if !slices.Contains(ids, fmt.Sprintf("%d:%d", dev, st.Ino)) {
			t.Errorf("missing legacy identity for dev %d", dev)
		}
	}
}
