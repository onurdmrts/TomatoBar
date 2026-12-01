<p align="center">
  <img src="assets/icon.png" width="99" height="99" alt="TomatoBar icon: a pixel-art tomato on a dark rounded square">
</p>

<h3 align="center"># TomatoBar - Touch Bar Pomodoro for macOS</h3>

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

I wanted a Pomodoro timer that felt less like a countdown and more like someone working next to me. So I made a little tomato.

While you focus, it sits at its desk and studies with you. When the break starts, it does what we all do: scrolls through Reels, plays a video game, puts on a movie with popcorn or makes a coffee. Sometimes it plays a DJ set. When you finish a session, its friends show up to celebrate.

<p align="center">
  <img src="assets/study.gif" width="132" height="90" alt="The tomato at its desk under a lamp, reading, writing and typing on a laptop.">
  &nbsp;
  <img src="assets/dj.gif" width="132" height="90" alt="The tomato in headphones, playing a DJ set on two turntables.">
  &nbsp;
  <img src="assets/celebration.gif" width="132" height="90" alt="The tomato jumping for joy as two tomato friends run in to hug it.">
</p>

Tap it and it finds something else to do. It plays football, shoots some hoops or challenges a lemon to tennis. The tomato always wins.

<p align="center">
  <img src="assets/tennis.gif" width="584" alt="The tomato plays tennis against a lemon across the bar and wins.">
</p>

<br>

#### Touch Bar or Screen Mode

<p align="center">
  <img src="assets/screen-mode.png" width="684" alt="TomatoBar in Screen Mode: a dark floating panel where the tomato plays a DJ set next to the timer.">
</p>

I made it for the Touch Bar first. It's always right there under your fingers, and most of the time it does nothing. Later I added Screen Mode, so the tomato can live in a small floating panel on any Mac. Both share the same timer.

<br>

#### Install

Download the DMG, drag TomatoBar into Applications and open it. You'll find a little tomato in your menu bar.

I haven't notarized it with Apple yet, so macOS will block it the first time. Go to System Settings › Privacy & Security and click **Open Anyway**.

<br>

#### Notes

It's a single Objective-C file of about 2,800 lines, [`main.m`](src/source/main.m), and every animation is drawn in code. The ones on this page come straight from it. No dependencies, no internet, no sound.

Touch Bar mode uses private macOS APIs, so a future update might break it. Screen Mode doesn't need them.

<br>

<p align="center"><sub>Made by Onur Demirtaş.</sub></p>
