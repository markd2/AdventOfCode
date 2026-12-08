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

## Day 3

### Part the first

tl;dr analyze a 141x141 grid of ons and offs, and count all the squares (of any size) formed by on-bits.

Want to reduce the amount of bogus scanning through the data, so should always avoid looking at empty
places.

so thinking of inhaling the data and making a fixed/binary 2-D array with the `#` and `.` values. That'll
make "is this location occupied" a fast array look up.

Also keep a list of the known locations.  When going "hey, do we have any 3x3 squares", walk this list,
and for each (x,y) there, look at (x+3,y), (x,y+3), (x+3,y+3). If all exist, we have a square anchored
there.

that'll mean (after initial pre-processing), we'll walk through that list once for each square size.
The sizes of squares is the size of the dimension of the over-arching array.  In my input its is 141x141,
which means 141 * length of list.  A quick vgrep shows ~15 per row, so 15 * 141 * 141, which is about
300K.  that's do-able.

Now langauge-wise, that list of x,ys.  Haven't done structures yet, so should figure out how to have
a point structure, then make an array of those. I can count the number of '#'s while making the
on/off list, and then use a `BEGIN` to dynamically size the list

twist? Thinking it'll become rectangles instead of squares.

(work work work, swear swear sware, write a C version, work work swear sware wtf omg dumb yay answer pl/i yay answer)

So, got bit by the "array too small" issue with the list of points - thought 1000 would be enough, but wasn't
smart enough to actually LOOK at the count or have some assert.  There were 1374.

Also got bit by a PL/I-ism - using put edit with too small a numeric field, it truncated the most significant
digits, so I saw

```
371: 141  47
372: 141  58
373: 141 101
374: 141 106
```

and thought "oh, 374 **totally** fits in 1000, I'm good".  

I had thought "I should try dynamic allocation in a BEGIN" which actually probably would have
prevented this problem.  (plus I found the "do until" syntax that would prevent having to process
the first line, get the order, and then do the rest of the lines.)  Maybe I should do that.

oooor, maybe not

```
    BEGIN;
        declare 1 points(treeCount),
                   2 row fixed,
                   2 column fixed;
        declare pointCount fixed init(0);

        declare (row, column) fixed;
        do row = 1 to order;
            do column = 1 to order;
                if grid(row, column) = 1 then do;
                    pointCount = pointCount + 1;
                    points(pointCount).row = row;  // compiler starts falling apart here.
```

gives internal compiler error. Need to try this on VMS if we have a PL/I compiler.  

No shade to Iron Spring - one-personing a gigantic complex language is pretty amazing.

#### Subscript range error

It *is* possibl to turn on subscript bounds checking.  Required pieces are `(subscriptrange):` decorating
the procedure handling the array, and then throw in a handler:

```
(subscriptrange):
florbmonster: procedure options(main);
...
    declare 1 points(1000),
               2 row fixed,
               2 column fixed;
    declare pointCount fixed init(0);

    on subscriptrange do;
        put skip list ('oops all subscripts');
        stop;
    end;
...
```


### Part the second

oof - rotational rectangles. I was never good at computational geometry.  Everything is
pixels on a grid.  Going to let the brain percolate on this. But I have a feeling it'll
be something like "every point needs to move horizontally by x and vertically by y, if
each of those visits a tree, then yay square". So the find squares will grow a loop to
do all combinations of (0...squareSize)x2 or something, making sure not double-count 
things

... work work work ...

well that was fun.  Actually took almost exactly two hours from "I finally have a bit
of time to work on this even though it's been percolating in my dead for five days"
to getting a correct answer.  it was the usual finding of corner cases (those were
the biggest bugaboo, now that I have array bounds checking turned on, so I don't need
to worry about that **as much** as before).

Speaking of array bounds checking. Any real penalty?  It takes about 29.2 seconds to run
on my CoderDeck, which is a 2011 macbook air. Turning off array bounds checking yielded
a run time of 29.0 seconds. So might as well leave it on.

----------



## Day 2

### Part the first

Farm that collects thunder from passing storms - cool.  Farm robot to follow a series of waypoints.
How far will the current program take it.

Colors roygbv, which repeat over and over ad infinitum.

The input is what color to go to next - the immeidate next color.  so r->o is 1, r->r is 6.

Looks like it starts at r, and then chews through the list one at a time.  Given a huge path, what distance is it?


unexpected sharp corner:

```
         do i = thing1 + 1 to length(ruler);
             if substr(ruler, i, 1) = next then do;
                 put skip list ('found second at index ', i);
                 thing2 = i;
                 leave;
         end;
```

notice that the if's do doesn't have a matching end.  so the loop above keept going.
No compiler error, but a warning (buried in the listing file) about `63 (WRN401)1 Extra END statements generated.`

Also, as expected, when using AI summary tools "hey in PL/I how do you
break out of a loop like a C break", it'l lie like the lying liars
they are.  Let's be careful out there.

yay part the first works.

### Part the second

Looks like need to sort the items in maximal order, roygbvroygbv
becomes rvgbyorvbgyor so sort by rvbgyor. That won't work,
though. "The program vrvbvg could be rearranged into rvvvbg, a total
distance of 33. which doesn't fit roygbv but just reversed.

So look at the algoirthm as outlines.  The longest distance is
a location to itself (since it has to skip over all of the
other colors), so once we're in a color, we can scoot through it
and consume them all, and from there, pick the next victim that's
the farthest away from the current letter.

the distance function can still be a workhorse for figuring out
what's the next biggest one.

Work through a string of roygbv, start with R, exhaust them.
Then replace the R with an X or a space or something, then
walk through the remaining items, do a distance from R
(or current) to each of them. Pick the biggest, and
then exhaust them. Replace with X.  repeat until done.

Need to make sure we don't get fooled by characters that are not in use - my
input doesn't have 'g' for instance (has all the others).

so should do a scan of the input, and build a string of candidate colors
to chew through. Luckily we all start on R.  arrrrrr

Hit two kind of sharp corners with the language. The first is that
this got treated as correct syntax (no errors, no warnings), but is
nonsensical (unless it's doing a logical not of the string address
or the string character resulting in a zero... that might make sense
in a weird way), but this loop never ran.  Should have been
`¬=`.

```
    do while (curPos ¬ ' ');
```

The second was a realization after I bashed my head against the proverbial
wall trying to figure out why I was under-counting, always
by a multiple of six (the length from the same location to another).

I threw out my prior attempt (keeping the "what's the next closest
letter).  I also was doing math at the time rather than accumulating
a list and then processing it (figured I'd save the memory).  That actually
may have been working correctly.  I noticed printing out the set of
seen locations that I was missing one. The "list" (actually a string)
of the letters of the locations was declared like this.

```
    declare seenLocations character(5) varying;
```

Not sure why I chose 5, maybe my off-by-one-start-with-zeros was thinking "ok, max index of
5 because 0...5 is the six locations).  Changing that to a 6 made everything sparkling.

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
