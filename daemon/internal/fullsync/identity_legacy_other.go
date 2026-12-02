//go:build !linux

package fullsync

// legacyIdentities: only Linux changed how folders are identified.
func legacyIdentities(string) []string { return nil }
