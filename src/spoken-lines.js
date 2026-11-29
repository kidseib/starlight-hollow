// Placeholder, committed on purpose.
//
// `npm run voice:script` replaces this file with the compiled script (400+
// sentences harvested from the content modules), and `npm run voice:bake`
// renders one clip per line. Both run automatically before dev, build and test,
// so this content is only what a fresh checkout sees for the half second before
// the compile overwrites it — but it has to exist, because `src/dialogue.js`
// imports it and a missing module breaks every entry point.
//
// Do not commit a generated version of this file: 67 kB of data would churn on
// every content tweak and the clips it names are not in the repository either.
export const SPOKEN = [];
