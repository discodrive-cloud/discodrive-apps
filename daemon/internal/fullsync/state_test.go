package fullsync

import (
	"os"
	"path/filepath"
	"testing"
	"time"
)

// A mirror's state written under an older key (one that still held the volume's
// device number) is adopted under the new key, so the folder is not set aside and
// downloaded again.
func TestLocateStateAdoptsNewestLegacyState(t *testing.T) {
	base := t.TempDir()
	older := filepath.Join(base, "legacy-older")
	newer := filepath.Join(base, "legacy-newer")
	write(t, filepath.Join(older, "state.db"), "older")
	write(t, filepath.Join(newer, "state.db"), "newer")
	write(t, filepath.Join(newer, "prepared.json"), "{}")
	past := time.Now().Add(-time.Hour)
	if err := os.Chtimes(filepath.Join(older, "state.db"), past, past); err != nil {
		t.Fatal(err)
	}
	state, err := locateState(base, "current", func() []string { return []string{"missing", "legacy-older", "legacy-newer"} })
	if err != nil {
		t.Fatal(err)
	}
	if state != filepath.Join(base, "current") {
		t.Fatal(state)
	}
	if read(t, filepath.Join(state, "state.db")) != "newer" {
		t.Fatal("adopted the wrong legacy state")
	}
	if _, err := os.Stat(newer); !os.IsNotExist(err) {
		t.Fatal("legacy state was copied, not moved")
	}
	if _, err := os.Stat(older); err != nil {
		t.Fatal("unrelated legacy state removed")
	}
	root := t.TempDir()
	write(t, filepath.Join(root, "note.md"), "synced")
	backup, err := prepare(root, state)
	if err != nil {
		t.Fatal(err)
	}
	if backup != "" || read(t, filepath.Join(root, "note.md")) != "synced" {
		t.Fatal("adopted mirror was set aside again")
	}
}

func TestLocateStateKeepsCurrentState(t *testing.T) {
	base := t.TempDir()
	write(t, filepath.Join(base, "current", "state.db"), "current")
	write(t, filepath.Join(base, "legacy", "state.db"), "legacy")
	called := false
	state, err := locateState(base, "current", func() []string { called = true; return []string{"legacy"} })
	if err != nil {
		t.Fatal(err)
	}
	if called || read(t, filepath.Join(state, "state.db")) != "current" {
		t.Fatal("current state replaced by legacy state")
	}
}

func TestLocateStateReplacesIncompleteCurrentState(t *testing.T) {
	base := t.TempDir()
	// A preparation that never opened its database leaves only bookkeeping behind.
	write(t, filepath.Join(base, "current", "last-backup.json"), "{}")
	write(t, filepath.Join(base, "legacy", "state.db"), "legacy")
	state, err := locateState(base, "current", func() []string { return []string{"legacy"} })
	if err != nil {
		t.Fatal(err)
	}
	if read(t, filepath.Join(state, "state.db")) != "legacy" {
		t.Fatal("legacy state not adopted")
	}
}

func TestLocateStateCreatesFreshState(t *testing.T) {
	base := filepath.Join(t.TempDir(), "full-sync")
	state, err := locateState(base, "current", func() []string { return []string{"none"} })
	if err != nil {
		t.Fatal(err)
	}
	entries, err := os.ReadDir(state)
	if err != nil || len(entries) != 0 {
		t.Fatal("fresh state not empty", err)
	}
}
