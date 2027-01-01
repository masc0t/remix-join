# remix-join

The page behind Remix invite links: `https://masc0t.github.io/remix-join/#<room code>` opens
`remix://join/<room code>` in the Remix app. The code stays after `#`, so it never reaches this site.

Someone with no Remix gets `remix-starter.exe` there. It holds nothing of Remix's own: it takes the
invite the page copied, asks for a name, waits for the host to let its player in, and fetches Remix from them.

On Linux the page shows a command instead. It runs `remix-join.sh`, which does the same with `remix-fetch-*-linux`.

`remix-fetch-*.exe` is the part of it that reaches the host. The starter downloads it from here and runs it
only if it is the very one it was built with. Keep the older ones: starters already downloaded need theirs.
