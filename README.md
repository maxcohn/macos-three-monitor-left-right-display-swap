# MacOS three monitor swap

I use a DisplayLink dock so I can drive three monitors on my M-series MacBook for work.
I constant issue I've had with this (since the M1s) is that reconnecting the dock will sometimes just swap the left and right displays in MacOS, requiring me to open up the display settings and re-arranging.

Finally, I had enough.
This script assumes monitors are positioned three in a row, `[L] [C] [R]`, and swaps the left and the right in the MacOS display settings.
There's an optional `--list` flag to list the monitor before swapping.
