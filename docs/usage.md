# Using Sunset

Click the sunset in the menu bar. **Done**, Escape or an outside click closes the panel. **Quit Sunset** stops automation and asks macOS to restore the previous keyboard settings.

## Manual brightness

Open **Manual** and drag **Keyboard brightness**. Moving the slider pauses Sunset without changing your active and idle levels. macOS can still adjust the backlight. Select **Resume automatic lighting** to return to your usual settings.

## Activity

**When active** and **When idle** set the two brightness levels. Use 0% to turn the light off. The 0.5% step can be close to 1% on some keyboards.

A key press or a modifier change counts as activity. **Trackpad** adds another trigger:

- **Off:** keyboard only.
- **Touch:** built-in trackpad contact.
- **Click:** clicks outside Sunset, including mouse clicks and tap-to-click when enabled in macOS.
- **Both:** touch or click.

**Dim after** starts once the light reaches the active level. Each key press, release or enabled pointer trigger resets the full delay. Holding a click keeps the light on. Input during dimming reverses the fade from the current brightness.

## Fades

Move **Fade in** or **Fade out** toward **Faster** for more acceleration. A short brightness change takes less time than a long one. The two default curves are mirror images.

Under **Curves**, left to right is progress and bottom to top is brightness. Click to add a point. Drag it to preview the brightness between your two limits while automation is enabled. A preview can light the keyboard outside scheduled hours. Release to save and resume automatic control. Option-click to remove a point or use the arrow to reset one curve.

## Schedule

Select **Schedule** and turn on **Daily schedule**. The default hours are 6 PM to 7 AM. Local time runs from **On** up to, but not including, **Off**. An earlier end time spans midnight. Equal times allow all-day operation. The backlight fades to zero outside those hours.

## Saved

Select **Saved**, enter a unique name and click **Save**. **Apply** restores the lighting settings, schedule and accent. Use the trash button to delete an entry. **Restore defaults** resets the current settings without deleting saved entries or changing login preferences.

Enable **Start at login** on the installed copy only. If macOS asks for approval, use **Approve in Settings**. The switch beside Sunset pauses automation without quitting.
