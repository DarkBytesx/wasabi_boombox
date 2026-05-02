# Enhanced Wasabi Boombox

An upgraded version of the original Wasabi Boombox with improved synchronization, global interactions, and automatic cleanup.

## Enhanced Features & Changes

- **Global Interactions**: Anyone can now interact with and pick up a placed boombox, not just the owner.
- **Server-Side Synchronization**: Boombox states (playing status, song, volume, distance) are now stored on the server.
- **Join-Sync Logic**: Reconnecting players or new joins automatically hear currently playing music.
- **Advanced Persistence**: Music continues playing and remains controllable even if the original placer leaves the server.
- **Automatic Resource Cleanup**: Restarting the resource automatically deletes all boombox props and stops all active audio.
- **Framework Support**: Built-in compatibility for both ESX and QBCore.
- **Optimized Performance**: 0.00ms on idle; efficient state syncing only when changes occur.

## Requirements
- [ox_lib](https://github.com/overextended/ox_lib)
- [xsound](https://github.com/Xogy/xsound)
- A target system: `ox_target`, `qtarget`, or `qb-target`.

## Installation
1. Add the item `boombox` to your inventory system.
2. The database table `boombox_songs` is created automatically on script start.
3. Ensure the dependencies are started before `wasabi_boombox`.

---
*Modified and Enhanced by CAT DEVELOPMENT*
