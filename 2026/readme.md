# AoC 2026

This year, PL/I, because why not.  Most of the work in the Iron Spring PL/I compiler
running on a 2011 MacBook Air in tty mode, using a flavor "Veronica Explains" 
WriterDeck.

And since I'm on the writerDeck, no graphical web browser.  Emacs "eww" mode works
very well, especially with the retro ascii aesthetic of adventofcode.com

I did tend to pre-proess files to stick a trailing space on the end of lines #lolPunchcards.


### emacs eww text browser notes

* `l` (lower-cass ell) to go back a page

----------

## Day 1

in a dusty shed, trying to find things in unlabeld
(but ID'd) boxes.  Looking for contraptions, gizmos,
and apparati.

### Part the first

given a list of IDs (two digits for test code,
three for realsies), find the three most common IDs,
and multiply them (the IDs) together.

Figured use an array to store the count for each ID, so with three digits, max
0...999 indieces, so ~4K of storage for four-byte ints (not sure exactly how big
a fixed is)

Then loop and read, look up and increment the count.

Then after that, loop through the list and aggregate the three most common elements.
O(N) even if it'll look a little messy.

predicting the twist will be something that makes that approach untenable.  Maybe 
there's a million IDs, or something other than simple max is needed.

Getting the top three maxen had a little round-and-round. Decided that these
lists are smol enough (2012 entries, interesting number) that going through
them three times (find the biggest, smash that down, find the biggest again,
etc).  I could have paramterized that into a loop and arrays and whatnot,
but went with three hardcoded variable names.

### Part the second

Twist is to use the bottom three most common dealies.  Mainly switching around some logic.
I'll wait until a later day requires this logic to generalize it out. #lazy

and yay got it right.

### reflections

First day with the new ~~hands~~ language, doing more than reading reference material
and playing with toy programs.  Kind of fun.  Was worried a bit that the twist today
would require more series introspection of the counts and ids, which probably would
have required making a tree (probably easier than a hash table).  I've read docs about
making structures and dynamical allocation and POINTERs, but will need a little chewing
to make sure I understand PL/I's approach to things.

Some pain points.

Not getting useful error messages from the makefile is kind of annoying.
I can open the `.lst` file in emacs and set it to auto-revert-mode to
refresh whenever I go to it. I have :alot: of muscle memory of killing such
a buffer when I'm done with it.

Also, runtime errors are kind of hard to track down. gdb is not useful since the
iron spring compiler (apparently) doesn't emit debug symbols (it might on OS/2, but
that's not an option for today.  Maybe I can steal the Multiprise 3000's establishment
controller...

The compiler segfaults sometimes.  Re-running it again works.

aggregate initialization of an array in the declare seemed to have uninitialized
elements. Like did 

```
    declare idCounts(1000) fixed initial (0);
```

But weirdly enough when running through all of them finding the biggest, got the
"you're using a bad number" around index 953 or some-such.  Putting in an 
explicit loop to initialzie works, as well as a statement doing `idCounts = 0` worked.
