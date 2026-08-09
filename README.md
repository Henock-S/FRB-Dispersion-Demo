# FRB-Dispersion-Demo
TL;DR Simulates FRB dispersion and recovers the DM with a brute-force de-dispersion search.

------------
ACTUAL READ-ME BELOW THIS:
If you're currently on Sparkans 9277 and reading this, stop doomscrolling github and get back to work lmaoooooooooo
------------

In FRB research and data collection, dispersion is the frequency dependent time delay a radio pulse experiences when travelling through an ionized plasma. As a signal travels from distant extragalactic sources to Earth, radio waves slow more than high frequency waves interacting with free electrons, causing the FRB to arrive stretched out across multiple frequencies. Quantifying this uses the Dispersion Measure (very creative i know) which is the **total column density of free electrons along the line of sight between the observer and the source, integrated over distance**. High DM = travelled through more matter, and vice versa.

This MatLab script a) generates and disperses a synthetic pulse, b) searches over trial DMs, and c) shows the recovered profile at best-fit DM. I understand brute-force search is O(n_DM x n_chan) could be sped up with FFT-based dedispersion.
