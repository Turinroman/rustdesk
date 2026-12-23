# TrackDesk 1.5.4 Windows acceptance checks

Use authorized test devices and confirm each incoming connection locally.

1. Connect to a 3840 × 2160 desktop from a 1366 × 768 laptop at 100%, 125% and 150% scaling. Verify all four corners and the taskbar are visible. Move the pointer along the edges and check that the desktop stays still.
2. Resize the window, toggle full screen, then switch to a portrait display. Verify aspect ratio and click targets at each corner.
3. Narrow the window with the top toolbar pinned. Verify every command remains reachable, including disconnect. Check the expanded and collapsed panel.
4. Hover each main control in Russian and check that its hint describes the action. On x64, check the drag handle and display modes too.
5. Choose original scale, reconnect and verify the preference. Restore fit mode and repeat. Check upgrades from 1.5.3 separately from clean installs.
6. Repeat on Windows x86 and x64. Record OS, DPI, display sizes and the installer SHA-256 with the results.
