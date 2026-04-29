## AparatMusic Downloader
> [!IMPORTANT]
> This project is only for personal usage, please do not use it for illegal purposes, and please do not use it in a production environment.

i played with aparatmusic.com api since 28/feb/2026(9 Esfand 1404) when governoment of iran blocked international internet access.so i decied to make a leecher for files of aparat music service.

## Usage
this repo contains only two bash script that runnable on MacOS/Linux systems \
First run `auth.sh` to create a login session
```bash
./auth.sh 09351112233
```
Second time you must do with `downloader.sh` to leech files:
```bash
./downloader.sh 09351992344 "https://aparatmusic.com/artists/BEPME5?playing_track_id=Rdedwp"
```
or with single track id:
```bash
./downloader.sh 09351992344 "Rdedwp"
```
that command downloads and saves mp3 files to folder named as *downloads*