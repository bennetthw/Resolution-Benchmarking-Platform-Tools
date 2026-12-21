# RESOLUTION BENCHMARKING PLATFORM TOOLS

This repository contains Fiji/ImageJ macros that can be used to reproduce measurements and image processing steps as performed in "A Resolution Benchmarking Platform for confocal and STED microscopy" Article in preparation December 2026. 

If you find the contents useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548 of the Advanced Optical Microscopy Facility (AOMF) RRID:SCR_027535 (UHN, Toronto).


# REQUIREMENTS

All macros should be run in Fiji/ImageJ
Some macros require that PTBIOP be added as an update site in order to use the PTBIOP FRC plugin: 
Help --> Update... --> Manage Sites --> search for PTBIOP, select --> Apply Changes --> Restart ImageJ


# CONTENTS

CropandMeasureFRC.ijm – Works with single images, requires ROIs – Measures resolution by FRC in multiple parts of an image.

FWHM-MeasureAllROI.ijm – Works with single images, requires ROIs – Measures resolution as FWHM in multiple parts of an image.

Green Fire LUT.lut – Not a macro. For rendering images in green and yellow.

mif2TifBatch.ijm – Works with a folder of images – saves selected images from multi-image-format files as single .tifs. Can be a required processing step to reformat images for use with other macros.

RBPmacro-validation-2026Dec20.zip – Not a macro. This zip file contains a version of the RBP macro with a set of simulated RBP files. It Is not a tool for other experiments, but can be used to validate the RBP macro.

RBPstyle-FRCandQC.ijm – Works with a folder of images – performs RBP style measurements of resolution and image quality. May need to be used with mif2tifBatch.ijm.

SaturationMeasurement.ijm – Works with single images – Measures percent saturation and generates magenta saturation image.

SaturatePostAcquisition-SaveTif-Batch.ijm – Works with a folder of images – saturates images post acquisition. Saves as tifs for further analysis. Can be used with or without mif2tifBatch.ijm.

SNRCalculatewithFRCthreshold.ijm – Works with single image pairs – Measures resolution by FRC, SNR, and percent image intensity.

SubsamplePower2ExportTifs.ijm – Works with all images open in Fiji – subsamples images into smaller regions with power of 2 dimensions for FRC measurement. Saves as .tifs.

SubsampleAddToROI.ijm – Works with a single image – creates ROI that subsample the image into smaller regions with power of 2 dimensions for FRC measurement. For visualization and validation of SubsamplePower2ExportTifs.ijm.



# INSTRUCTIONS

CropandMeasureFRC.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ macro performs FRC measurements for specific sub-regions of an image by doing the following:
//Saves all ROIs in the ROI manager as a zip file,
//Uses these ROIs to crop and measure the resolution by 2-FRC, PTBIOP must be added as an ImageJ update site.
//FRC results are saved as a results table. 
//An image of each cropped ROI is also saved.
//For Resolution Benchmarking Paper Extended Data Fig 1c cropped images, these ROIs were all specified to be 128x128px

//INSTRUCTIONS:
//Start with one image open/selected,
//Each ROI must be a square power of 2 for FRC), 
//Use the ROI Manager --> More --> Specify tool to create the first ROI.
//Select this ROI from the Manager, reposition it then "Update" it in the manager.
//To add more ROIs of the same size reposition then "Add" the new position to the ROI Manager.
//Before you "Run" this macro, the ROI manager should contain all the ROIs for cropping specific regions.


FWHM-MeasureAllROI.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ macro performs FWHM measurements for line profiles across an image by doing the following:
//Saves all ROIs in the ROI manager as a zip file.
//Uses these ROIs to make a line profile plot.
//Fits to a gaussian.
//Calculates FWHM for the gaussian fit, saves as a results table. 
//Used for Resolution Benchmarking Paper Figure 1c-d and Extended Data Fig 1g.

//INSTRUCTIONS:
//Start with an image open. 
//Annotate the image with lines through the structures for which FWHM is to be measured.
//For resolution benchmarking, these should be sub-resolution structures that are well separated from other structures, and unlikely (based on size/brightness) to be doublet or larger clump.
//Results will need to be further filtered to correct fitting errors: remove results that are orders of magnitude too large.


Green Fire LUT.lut

This is the custom LUT used to render CLSM images of the actinAF488 sample in the Resolution Benchmarking Platform. Values close to saturation appear yellow instead of green to emphasize contrast in the image. To use it, simply open it in Fiji with the desired image selected. 


mif2TifBatch.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ macro exports images from multi-image-file formats such as .lif files to single .tifs with no other processing steps.
//Multiple MIF files can processed at the same time.
//The number of images that can be conveniently opened in a single MIF is limited to ~200. 
//Organize your images in their original file format to stay well below this limit.
//For tile scans, move unstitched images to a separate file if they are not needed at this stage.
//Put the multi-image format (MIF) files that you are working with in a single folder.
//When they open through the bio-formats importer window, select only the images that need to be exported.
//If the bio-formats importer does not open, it may be temporarily disabled from having run a windowless version.
//To enable it again, run it manually once: Plugins --> Bio-Formats --> Bio-Formats Importer --> select any file, close it, then run this macro again.
//Nothing needs to be edited in the macro directly. When you are ready, select "Run"!


RBPmacro-validation-2026Dec20.zip

This zip file contains a version of the RBP macro with a set of simulated RBP files. It Is not a tool for other experiments, but can be used to validate the RBP macro.
INSTRUCTIONS
Download zip file. Decompress. 
PTBIOP must be added as an update site, add if needed.
Open the macro in Fiji. Run the macro. 


RBPstyle-FRCandQC.ijm

//First added 2026Dec20, Current Version 2026Dec20
//Automatic FRC and QC macro for Fiji/ImageJ in the style of the Resolution Benchmarking Platform. Article in preparation December 2026. 
//This macro uses the FRC Plugin by PTBIOP, which can be installed by adding PTBIOP as an update site
//Help --> Update... --> Manage Sites --> search for PTBIOP, select --> Apply Changes --> Restart ImageJ

//INSTRUCTIONS BEFORE YOU START
//Be aware that this script will activate a windowless Bio-Formats Import window which will only open the first image in a multi-image file. This will become the default for this plugin until you manually open an import window.
//Know the location where your images are. Multi-image formats like lifs should be converted to tifs first.
//Images should be organized such that all images in a given folder were acquired with the same technique and same objective.
//Know the location where you wish to export the results.
//Nothing needs to be edited in the macro directly. Just select "Run" when ready!


SaturationMeasurement.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ macro measures percent saturation for a single image.
//This measurement is used as part of the Resolution Benchmarking Platform, 
//Key figures: Figure 5g, Extended Data Fig 8. In preparation Dec 2026
//This macro calculates the signal to noise ratio for an FRC image pair
//Saturation is defined by the maximum pixel value in the image, not the bit depth of the image.

//INSTRUCTIONS:
//Start with the image you want to measure open and selected.
//To perform these measurements in batch on a folder of images, use the RBPstyle-autoFRCandQC macro instead.


SaturatePostAcquisition-SaveTif-Batch.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ macro loads, adjusts, and exports the adjusted images as .tifs 
//Saturation in the exported .tifs occurs at specific image gray values in the original data.
//To reproduce the post acquisition image saturation levels in the Resolution Benchmarking Paper, in preparation Dec 2026, Extended Data Fig.8a-b
//The array used with 8bit images in the paper was: ceilings=newArray(255,200,150,100,50,20,2);
//To test other levels of saturation, edit the array called "ceilings"
//When you are ready, select "Run"! 
//You will be prompted to select a folder containing your images to saturate, and specify a folder where the saturated images should be stored.


SNRCalculatewithFRCthreshold.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ macro performs an FRC measurement, calculates SNR, and the difference in image intensity between a pair of images
//The SNR measurement process is graphically reported in the Resolution Benchmarking Paper Extended Data Fig 6a. In preparation Dec 2026
//This macro calculates the signal to noise ratio for an FRC image pair
//Signal is defined as the integrated density of the image
//Noise is defined as the inverse FFT of frequencies > one-seventh thresholded FRC

//INSTRUCTIONS:
//Start with the image you want to measure open.
//This macro works with one image at a time, but multiple images can be open. A dialog box will appear prompting to select the image you want to measure.
//To perform these measurements in batch on a folder of images, use the RBPstyle-autoFRCandQC macro instead.


SubsamplePower2ExportTifs.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Fiji/ImageJ Macro subsamples the centre of images 2048x2048px or larger into:
//- a single 2048x2048px image,
//- a single 1024px image, 
//- 9 512px images, 
//- and 36 256px images.

//This macro was used to measure resolution in subsamples images, as in Extended Data Fig. 7 of the Resolution Benchmarking Platform paper, in preparation 2026

//INSTRUCTIONS:
//Start with all the images to be sampled open in Fiji
//The code can be run as is. Try that first. 
//If an error is encountered, or it would be more convenient to hardcode the "outpath" where the subsampled images will be stored, then consider "OPTION 1." below.


SubsampleAddToROI.ijm

//First added 2026Dec20, Current Version 2026Dec20
//This Macro adds ROIs to the ROI manager that will subsample an image in the following ways:
//- a single 1024x1024 ROI in the centre
//- 9 512x512 ROIs in the centre
//- 36 256x256 ROIs in the centre
//
//The starting image should be 1536x1536px or larger.
//These ROIs were used to visualize how images were subsampled using the Power2Subsample macro.
//As in Extended Data Fig. 7a of the Resolution Benchmarking Platform paper, in preparation 2026
<img width="468" height="637" alt="image" src="https://github.com/user-attachments/assets/89810118-ba7a-43f5-a4dc-32f0c06743d9" />
