# REPEAT DCL

This is a DCL script that repeats a command over a series of files in a directory or in a pre-created list.

## History
This script was originally written in 1984 or early 1985, and modified in 2011. Probably one of the oldest things on GitHub :smile:
I personally use this script very often, at least once a month over the past 40 years. Sometimes multiple times a day.

## Usage

The basic syntax is

    $ REPEAT command file_list|input_file [trailing commands] [trailing_commands...]

Here are some examples.

    $ REPEAT DIFFERENCES *.RMS; [-.DEV]            ! Compares each RMS with the same RMS in [-.DEV]
    $ DIRECTORY/NOHEAD/NOTRAIL/OUT=RMS.LST *.RMS;  ! Create a list of files
    $ REPEAT DIFFERENCES @RMS.LST [-.DEV]          ! Uses the files listed in RMS.LST
    $ REPEAT "SET FILE/OWNER=PARENT" @RMS.LST      ! If you want spaces in the command, enclose in quotes
    $ REPEAT "SEARCH" @RMS.LST AUTHOR /WINDOW/LOG  ! Trailing commands can be added at the end
