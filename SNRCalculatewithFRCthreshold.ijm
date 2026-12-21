//Version 2026Dec20
//This Fiji/ImageJ macro performs an FRC measurement, calculates SNR, and the difference in image intensity between a pair of images
//The SNR measurement process is graphically reported in the Resolution Benchmarking Paper Extended Data Fig 6a. In preparation Dec 2026
//This macro calculates the signal to noise ratio for an FRC image pair
//Signal is defined as the integrated density of the image
//Noise is defined as the inverse FFT of frequencies > one-seventh thresholded FRC
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548


//INSTRUCTIONS:
//Start with the image you want to measure open.
//This macro works with one image at a time, but multiple images can be open. A dialog box will appear prompting to select the image you want to measure.
//To perform these measurements in batch on a folder of images, use the RBPstyle-autoFRCandQC macro instead.



currenttitle=getInfo("image.title");
Dialog.create("Choose Image Pair"); 
Dialog.addImageChoice("Choose Image Pair") 
Dialog.show();
originaltitle = Dialog.getImageChoice();
selectWindow(originaltitle);
run("Duplicate...", "duplicate");
rename("image");
title = getInfo("image.title");


//****** UNCOMMENT This section if all measurements should be made on 8-bit versions of the image.
//	run("Enhance Contrast...", "saturated=0.0000001 process_all");
//	run("Apply LUT", "stack");
//  setOption("ScaleConversions", true);
//  run("8-bit");
//*******************************************************************

//Crop to the nearest power of 2
imheight = getHeight();
imwidth = getWidth();
getPixelSize(unit, pixelWidth, pixelHeight);
pixelWidthnm = pixelWidth*1000;
if (imheight<imwidth) {imdim = imheight;}
else { imdim = imwidth;}
      
if (imdim>=256) targetsize = 256;
if (imdim>=512) targetsize = 512;
if (imdim>=1024) targetsize = 1024;
if (imdim>=2048) targetsize = 2048;
//targetsize = 512;
makeRectangle((imheight-targetsize)/2, (imwidth-targetsize)/2, targetsize, targetsize);
run("Crop");

//Run the FRC calculation
run("Stack to Images");
image1=title+"-0001";
image2=title+"-0002";
threshtoken= "] resolution=[Fixed 1/7]";
plugintxt= "image_1=[" + image1 + "] image_2=[" + image2 + threshtoken + " display";
run("FRC Calculation...", plugintxt);

//Extract the FRC threshold
selectWindow("FRC Results");
noisethresholdfreq = 1/Table.get("FRC [Fixed 1/7]",Table.size-1);
resolution = 1000*Table.get("FRC [Fixed 1/7] Calibrated [micron]",Table.size-1);
//Measure the signal in the image
title=image1;	
selectWindow(title);
run("Select All");
roiManager("Add"); roiManager("Select", roiManager("count")-1);
run("Set Measurements...", "integrated redirect=None decimal=3");
roiManager("Measure");
selectWindow("Results");
signal = Table.get("IntDen",Table.size-1);

title2=image2;	
selectWindow(title2);
roiManager("Select", roiManager("count")-1);
run("Set Measurements...", "integrated redirect=None decimal=3");
roiManager("Measure");
selectWindow("Results");
signal2 = Table.get("IntDen",Table.size-1);

//FFT the first image of the FRC pair
selectWindow(title); run("FFT"); fft_im="FFT of "+title;
getDimensions(width, height, channels, slices, frames);
freqperpx=0.5/(width/2);
originpx_x=width/2;
originpx_y=height/2;
filterwidth = (noisethresholdfreq/freqperpx)*2;
makeOval(originpx_x-filterwidth/2, originpx_y-filterwidth/2, filterwidth, filterwidth);

//Remove the correlated frequencies from the FFT, then inverse FFT and calculate noise (integrated density)
run("Clear", "slice");
run("Inverse FFT");ifft_im="Inverse FFT of "+title; 
roiManager("Select", roiManager("count")-1);
roiManager("Measure");
selectWindow("Results");
noise = Table.get("IntDen",Table.size-1);

//Calculate SNR and bleaching
SNR=signal/noise;
bleaching = (1-signal2/signal)*100;
print(originaltitle + "  RESULTS  Resolution: " +resolution + " nm, SNR: " + SNR + ", % Intensity Difference: " + bleaching);

//close fft images and clear ROI manager
close(ifft_im); close(fft_im); close("Results"); close(image1); close(image2);
roiManager("Deselect"); roiManager("Delete");
