<p align="center">
  <img src="assets/icon.png" width="99" height="99" alt="TomatoBar icon: a pixel-art tomato on a dark rounded square">
</p>

<h3 align="center">TomatoBar</h3>

<p align="center">A little company while you work.</p>

<p align="center">
  <a href="https://github.com/onurdmrts/TomatoBar/releases/latest/download/TomatoBar.dmg"><b>Download for Mac</b></a>
  <br>
  <sub>Version 1.5.0 &nbsp;·&nbsp; macOS 12 or later &nbsp;·&nbsp; Apple silicon and Intel</sub>
</p>

<br>

<p align="center">
  <img src="assets/touch-bar.png" width="768" alt="TomatoBar in the Touch Bar: the tomato studies at its desk next to the focus timer, with pause, reset and break buttons.">
</p>

<br>

A Pomodoro timer for the Mac: 25 minutes of focus, a 5-minute break, and a small pixel-art tomato that keeps you company. It studies while you focus, takes breaks with you and celebrates when you finish.

<p align="center">
  <img src="assets/study.gif" width="132" height="90" alt="The tomato at its desk under a lamp, reading, writing and typing on a laptop.">
  &nbsp;
  <img src="assets/dj.gif" width="132" height="90" alt="The tomato in headphones, playing a DJ set on two turntables.">
  &nbsp;
  <img src="assets/celebration.gif" width="132" height="90" alt="The tomato jumping for joy as two tomato friends run in to hug it.">
</p>

<p align="center">
  <img src="assets/tennis.gif" width="584" alt="The tomato plays tennis against a lemon across the bar and wins.">
</p>

<br>

#### Touch Bar or Screen Mode

<p align="center">
  <img src="assets/screen-mode.png" width="684" alt="TomatoBar in Screen Mode: a dark floating panel where the tomato plays a DJ set next to the timer.">
</p>

On a MacBook Pro with a Touch Bar, it lives in the Touch Bar. On any other Mac, it floats in a small panel on your screen. Both share one timer.

<br>

#### Install

Download the DMG, drag TomatoBar into Applications and open it. A tomato appears in the menu bar with all the controls.

TomatoBar isn't notarized by Apple yet, so macOS blocks it the first time. To allow it, click **Open Anyway** in System Settings › Privacy & Security.

<br>

#### Notes

- Objective-C, AppKit and Core Graphics in a single file, [`main.m`](src/source/main.m). No dependencies, no network access, no sound.
- Touch Bar mode uses private macOS APIs, so a future macOS update could break it. Screen Mode doesn't use them.
- The animations above are rendered straight from the app's drawing code. Only the text is left out.
- Developed with AI assistance.

<br>

<p align="center"><sub>Made by Onur Demirtaş.</sub></p>
