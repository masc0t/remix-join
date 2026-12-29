# remix-join

The page behind Remix invite links: `https://masc0t.github.io/remix-join/#<room code>` opens
`remix://join/<room code>` in the Remix app. The code stays after `#`, so it never reaches this site.

Someone with no Remix gets `remix-starter.exe` there. It holds nothing of Remix's own: it finds the host's
room by the code in its file name, waits for the host to let its player in, and fetches Remix from them.

`remix-fetch-*.exe` is the part of it that reaches the host. The starter downloads it from here and runs it
only if it is the very one it was built with. Keep the older ones: starters already downloaded need theirs.
