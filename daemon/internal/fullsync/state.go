package fullsync

import (
	"crypto/sha256"
	"fmt"
	"os"
	"path/filepath"
)

// stateKey names a mirror's state directory: one per server, device, folder path and
// folder identity, so another account or a replacement folder never inherits history.
func stateKey(serverURL, deviceToken, root, id string) string {
	return fmt.Sprintf("%x", sha256.Sum256([]byte(serverURL+"\n"+deviceToken+"\n"+root+"\n"+id)))
}

// locateState returns the state directory for key under base. When it holds no
// database yet, the newest state found under one of the legacy keys is moved there:
// the same mirror recorded under an older identity scheme, which must not be set aside
// and downloaded again. legacy is only called when that lookup is needed.
func locateState(base, key string, legacy func() []string) (string, error) {
	dir := filepath.Join(base, key)
	if _, err := os.Stat(filepath.Join(dir, "state.db")); err == nil {
		return dir, nil
	}
	if entries, err := os.ReadDir(base); err == nil && len(entries) > 0 {
		present := make(map[string]bool, len(entries))
		for _, e := range entries {
			present[e.Name()] = e.IsDir()
		}
		best, newest := "", int64(0)
		for _, k := range legacy() {
			if k == key || !present[k] {
				continue
			}
			info, err := os.Stat(filepath.Join(base, k, "state.db"))
			if err == nil && (best == "" || info.ModTime().UnixNano() > newest) {
				best, newest = k, info.ModTime().UnixNano()
			}
		}
		if best != "" {
			// Without a database the current directory holds only bookkeeping of a
			// preparation that never completed.
			if err := os.RemoveAll(dir); err != nil {
				return "", err
			}
			if err := os.Rename(filepath.Join(base, best), dir); err != nil {
				return "", err
			}
		}
	}
	return dir, os.MkdirAll(dir, 0700)
}
