//Version 2026Dec20
//This Fiji/ImageJ macro measures percent saturation for a single image.
//This measurement is used as part of the Resolution Benchmarking Platform, 
//Key figures: Figure 5g, Extended Data Fig 8. In preparation Dec 2026
//This macro calculates the signal to noise ratio for an FRC image pair
//Saturation is defined by the maximum pixel value in the image, not the bit depth of the image.
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548


//INSTRUCTIONS:
//Start with the image you want to measure open and selected.
//To perform these measurements in batch on a folder of images, use the RBPstyle-autoFRCandQC macro instead.


title = getInfo("image.title");
run("Select All");
roiManager("Add"); roiManager("Select", roiManager("Count")-1);
run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
roiManager("Measure");
selectWindow("Results");
maxsignal = Table.get("Max",Table.size-1);
run("Clear Results"); if (roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
intthresh = maxsignal;
run("Duplicate...", " "); rename("satmask1"); resetMinAndMax; 
setThreshold(intthresh, intthresh, "raw");
setOption("BlackBackground", true);
run("Convert to Mask", "background=Dark only black create");
run("Analyze Particles...", "clear summarize slice");
selectWindow("Summary");
perSatPx1=Table.get("%Area",Table.size-1);
close("satmask1");
close("Summary");
print(title+" Percent Saturated Pixels (max 100% scale): "perSatPx1);


//Make a magenta saturation figure, makes a new window.
run("HiLo");
run("RGB Color");
run("Replace Red with Magenta");
