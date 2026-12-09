<p align="center">
  <img src="website/assets/pasteboard-icon.png" width="100" alt="Pasteboard icon">
</p>

<h1 align="center">Pasteboard</h1>
<p align="center">A visual worktable for Mac.</p>
<p align="center">
  <a href="https://github.com/leolunelove/pasteboard/releases/latest/download/Pasteboard-Mac.zip"><strong>Download for Mac</strong></a>
  &nbsp; · &nbsp;
  <a href="https://leolunelove.github.io/pasteboard/">Website</a>
  &nbsp; · &nbsp;
  <a href="https://github.com/leolunelove/pasteboard/releases">Release notes</a>
</p>

<p align="center">Apple Silicon · macOS 13 or later · Early preview</p>

![A Pasteboard board with artwork, notes and colour swatches](website/assets/pasteboard-board.png)

Paste images, notes and colours onto an infinite board. Move things around, collect a few references, and see what comes together.

> **Work in progress.** Pasteboard is an early preview. Expect rough edges, and keep a separate backup of important boards. The Mac download is locally signed and has not yet been notarized by Apple; macOS may prevent it from opening.

## Get started

1. [Download the latest Mac ZIP](https://github.com/leolunelove/pasteboard/releases/latest/download/Pasteboard-Mac.zip).
2. Unzip it and move **Pasteboard.app** to a writable Applications folder.
3. Open the app, then press **⌘V** to paste an image or some text.

No account is needed in the app. Boards and images stay on your Mac. The website introduces the app; it is not a browser version of the board.

## A little room for everything

- **Export and send to your phone:** select any image, note or group and use **Export & Share** at the top right, or right-click → **Export PNG**, **Export PDF**, **Copy as PNG**, **AirDrop** or **Share**. No Ready to Post status is needed. The native export panel groups sending, copying and saving controls. AirDrop opens the macOS device chooser with a temporary transparent PNG; groups are combined into one image. With no selection, toolbar and File menu actions use the whole board. Selected exports are trimmed to the artwork bounds; videos appear as still posters in PNG/PDF. Temporary sharing files are removed after completion or cancellation.
- **Folders and design sections:** create folders inside workspaces or other folders with **New Folder**. For an existing board such as “Shirts”, right-click → **Turn into Folder** to keep its content in an inner board. Select boards directly in the left sidebar: ⌘-click, Shift-click a range, or right-click → **Select for Merge**. The checklist button beside Workspaces also starts selection. Choose two or more boards in the same folder, then **Merge boards** in the sidebar. Selection stays in sync with the folder overview; Esc or Done exits. The originals become a single board with named sections; a local backup is saved first and ⌘Z restores the originals. Click a section title to zoom into it, use **Sections** to jump between designs, and **Overview / ⌘0** to fit everything. Right-click a section title to rename it. Notes, images, groups, videos and saved post captions remain editable.

- **Global ready collection:** **Ready to post** sits above Workspaces in the sidebar and gathers marked images and frames from every workspace, labelled with their workspace/page. Workspace overviews still show their own ready posts.
- **Video references:** paste or drop a supported local video (such as MP4 or MOV), or choose **Media / ⌘O**. Press the poster’s Play button, double-click, or right-click → **Play Video…** to open a resizable native player with pause, seeking, volume and fullscreen controls. Imported files are copied into local storage; videos survive reopening, page moves and backups. Paste a full YouTube watch, short, live or `youtu.be` link to create a video card. YouTube loads only after Play, using its embedded player, with **Open on YouTube** available when playback is restricted. Videos and frames containing videos cannot be marked for posts. Portable board copies include clips, with a 256 MB media limit for copies containing video; automatic local backups retain larger clips too.
- **Ready to post:** select an image, group, or a few images and notes, then right-click → **Mark Ready to Post…**. Each workspace shows its ready posts above its pages. Open a post to save a caption and preview Instagram Feed/Story, LinkedIn or X. **Copy/Save Preview** includes the social layout and caption; **Copy/Save Image** exports just the original artwork with transparency. **Copy Caption** copies editable text. Drafts save on closing the preview, with Save Draft, or when the app quits or updates. Incomplete frames cannot export; move missing items back or unmark and mark a new selection. Duplicates start unmarked. Previews are illustrative and do not publish to social accounts.

- **Figma:** use Figma’s **Copy/Paste as → Copy as SVG** for vector artwork, or **Copy as PNG**, then paste with ⌘V. Private Figma layer payloads show a clear instruction instead of becoming a note.
- **SVG colours:** select an SVG and choose **Edit → Recolour SVG…** or right-click → **Recolour SVG…**. Choose a colour or enter its HEX value. Changes are undoable and other copies keep their original colours.
- **Workspace overview:** click a workspace to see its pages as visual cards. Existing main-board items move into a new inner **Board** page on first launch, after saving a backup. Open, create, rename or delete pages from the overview. Pasting there starts a new page.
- **Images and text:** paste or drop images, transparent PNGs, SVG artwork and notes. Add colour swatches with visible HEX values.
- **Your preferred appearance:** Dark is the default. Choose Dark, Light or System in Settings from the sidebar or Pasteboard → Settings (⌘,). Existing saved choices are preserved. Artwork and exports keep their original colours.
- **Responsive feedback:** short folder/board transitions, hover and press responses, and a gentle arrival cue for pasted items. Dragging immediately takes over. Motion respects macOS Reduce Motion and leaves board coordinates, exports and undo unchanged.
- **An infinite board:** pan, zoom, find items with Tab, or jump around using the minimap.
- **Arrange together:** move and resize groups in proportion, with alignment and equal-spacing guides. Use **Arrange** to align or distribute selected items; complete groups move as single objects.
- **Keep things organised:** workspaces, named pages, drag between pages, search and locking.
- **Refine and share:** non-destructive image cropping, source links, and PNG or PDF export.
- **Keep a copy:** local autosave, automatic backup checkpoints, and portable board exports.

## Update from the app

Open **Pasteboard → Check for Updates…**, or choose **App updates** in the sidebar. When a newer GitHub release is available, click **Update and Relaunch**.

The app downloads the release, verifies its SHA-256 checksum and app identity, saves your boards, and relaunches into the new version. Failed verification leaves the current app in place. If the installer cannot launch the replacement, it restores the previous app. The app needs to be in a writable location.

Checking GitHub requires an internet connection. Checks are initiated from the update screen; updates do not install silently. Older versions that only support the local build channel need this GitHub-enabled version installed once.

## Handy keys

| Action                        | Shortcut                           |
| ----------------------------- | ---------------------------------- |
| Paste                         | ⌘V                                 |
| Add a note / colour swatch    | T / S                              |
| Pan                           | Space + drag, or two-finger scroll |
| Zoom                          | Pinch, or ⌘+ / ⌘−                  |
| Fit the board                 | ⌘0                                 |
| Fit selected items            | ⇧⌘0                                |
| Cancel a move or resize       | Esc                                |
| Next / previous item or group | Tab / Shift-Tab                    |
| Next / previous section       | Option-Tab / Shift-Option-Tab       |
| Back to parent folder         | ⌘[                                |
| Group / ungroup               | ⌘G / ⇧⌘G                           |
| Search                        | ⌘F                                 |
| Undo / redo                   | ⌘Z / ⇧⌘Z                           |

## Build locally

Requires macOS 13 or later and Apple’s Xcode Command Line Tools. The included release targets Apple Silicon. A local build uses the Mac’s current architecture.

```sh
./mac/build.sh
open mac/Pasteboard.app
```

There are no third-party runtime dependencies. The app uses Swift, AppKit and native macOS frameworks. `mac/Source/` contains the application and its native regression checks. The app’s **Help → Run Self-Check** command exercises temporary boards.

After building, run `./scripts/test-updates.sh` to verify remote-update metadata, failed downloads, checksums, archive restrictions, app validation, installation and rollback using disposable app copies.

Run `./scripts/test-canvas.sh` to check retained panning, group locking, zoom and guide geometry, live appearance changes, grid/minimap caching, export colours and final autosave after a gesture. `./scripts/test-canvas.sh --benchmark` prints the median time in milliseconds for 1,000 retained canvas updates with an 800-card fixture; it excludes drawing and screen refresh.

Swift formatting is defined in `.swift-format`. Apply it with `xcrun swift-format format --in-place --recursive mac/Source tests`. Updater metadata, HTTPS transfer, installation and window presentation live in separate modules.

Run `./scripts/test-core.sh` to check pointer cancellation, alignment/distribution, original image clipboard bytes and aspect ratios, spacing, pages, backup restoration, cropping, navigation, minimap controls, SVG handling and swatches.

For an extended reliability run, use `./scripts/test-soak.sh 4800` (80 minutes). It uses temporary boards to exercise randomized edits, undo/redo, page changes, image imports, rendering and save/reload checks. The script snapshots its test sources before compiling, so development can continue while it runs.

## Project layout

```text
mac/         Native Mac app, build script and release notes
website/     Static website source
scripts/     Release packaging helper
```

Release ZIPs live in [GitHub Releases](https://github.com/leolunelove/pasteboard/releases), rather than the source tree. The demonstration board is sample content. No personal boards, imported user images, local backups or credentials are included here.

The website is hosted on [GitHub Pages](https://leolunelove.github.io/pasteboard/). The **Publish website** workflow deploys `website/` when its files change on `main`, or when run manually. The download button uses the latest GitHub release; the app updater uses the matching manifest from that same release.

To prepare a release after building, run `python3 scripts/package-release.py`. Publish the generated ZIP and update manifest together in a GitHub release with a matching `vX.Y.Z` tag, marked as the latest release. See [release instructions](scripts/RELEASING.md).
