//Version 2026Dec20
//Automatic FRC and QC macro for Fiji/ImageJ in the style of the Resolution Benchmarking Platform. Article in preparation December 2026. 
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548

//This macro uses the FRC Plugin by PTBIOP, which can be installed by adding PTBIOP as an update site
//Help --> Update... --> Manage Sites --> search for PTBIOP, select --> Apply Changes --> Restart ImageJ

//INSTRUCTIONS BEFORE YOU START
//Be aware that this script will activate a windowless Bio-Formats Import window which will only open the first image in a multi-image file. This will become the default for this plugin until you manually open an import window.
//Know the location where your images are. Multi-image formats like lifs should be converted to tifs first.
//Images should be organized such that all images in a given folder were acquired with the same technique and same objective.
//Know the location where you wish to export the results.
//Nothing needs to be edited in the macro directly. Just select "Run" when ready!

setBatchMode(true); 
close("*"); run("Clear Results"); //roiManager("Deselect"); roiManager("Delete");
print("Automatic FRC and QC Macro provided by Henrietta W. Bennett, ORCID: 0009-0008-8215-2548, of the Advanced Optical Microscopy Facility (AOMF) RRID:SCR_027535 (UHN Toronto)");
print("Based on the Resolution Benchmarking Platform aomf.ca/#benchmarking\n");
print("Be aware that this script will activate a windowless Bio-Formats Import option which will only open the first image in a multi-image file. \nThis will become the default for this plugin until you manually open an import window: Plugins --> Bio-Formats --> Bio-Formats Importer");

//Collect key metadata for images in the dataset
Tchoices = newArray("Confocal CLSM", "STED", "Other");
Dialog.create("Technique and objective Info"); 
Dialog.addMessage("Enter information about the technique and objective used to capture these images.");
Dialog.addString("Enter a comment about the analysis you are about to perform", "TestingThisMacro");
Dialog.addChoice("Technique:", Tchoices, "Other");
Dialog.addNumber("Mag:" , 60);
Dialog.addNumber("Numerical Aperture (NA):", 1.4);
Dialog.addString("Immersion:", "oil");
Dialog.show();
batchcomment = Dialog.getString();
technique = Dialog.getChoice();
extractedMag=Dialog.getNumber();
extractedNA=Dialog.getNumber();
immersion=Dialog.getString();
print("Technique: "+ technique + "\nObjective: "+extractedMag+"x/"+extractedNA+"NA"+immersion);

outpath=0; inpath=0;
//********** 1a. ADD YOUR PATHS HERE - make sure paths contain forward slashes "/"******************
//inpath = [Replace this with the path for where the files should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/ToMeasure/";
//outpath=[Replace this with the path for where the files should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/RBPstyleResults/";

//********* 1b. DEFINE PATHS WITH DIALOG WINDOWS ***********************************************************************
if (outpath==0 || inpath==0){
	print("Choose the folder containing your images for FRC analysis"); 
	inpath = getDirectory("Choose the folder containing your images for FRC analysis"); print(inpath);
	print("Choose a location to store your results, this should NOT be the same folder containing your images"); 
outpath = getDirectory("Choose a location to store your results, this should NOT be the same folder containing your images"); print(outpath);
}
//*********************************************************************************************************************
print("\nIf you recieve an error opening the files, this is likely because the path contains backslashes instead of forward slashes. This happens on Windows machines. \nUse folder paths recorded in this log window to copy them directly into the macro (section 1a) then correct the back slashes to forward slashes.\nUncomment section 1a. and comment out section 1b.\n"); 



expectedSTEDlimit=40;
expectedConfocalLimit=178;


getDateAndTime(year, month, dayOfWeek, dayOfMonth, hour, minute, second, msec);
if (dayOfMonth <=9){ dayOfMonth = "0"+dayOfMonth;}

thresh="Fixed 1/7";
threshtoken= "] resolution=[Fixed 1/7] display";  threshHeader="FRC [Fixed 1/7]"; threshHeaderCal="FRC [Fixed 1/7] Calibrated [micron]";
threshtoken2= "] resolution=[Three sigma] display"; threshHeader2="FRC [Three sigma]"; threshHeader2Cal="FRC [Three sigma] Calibrated [micron]";
threshtoken3= "] resolution=[Half-bit] display"; threshHeader3="FRC [Half-bit]"; threshHeader3Cal="FRC [Half-bit] Calibrated [micron]";
threshHeaders=newArray(threshHeader,threshHeader2,threshHeader3);
threshHeadersCal=newArray(threshHeaderCal,threshHeader2Cal,threshHeader3Cal);


outpath = outpath + "FRCresults-"+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"/";
File.makeDirectory(outpath);
File.makeDirectory(outpath+"Curves/");
File.makeDirectory(outpath+"FFTs/");
imresultstableName="RBP-Results"; Table.create(imresultstableName); Table.set("Label",0,"Results-"+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute);
list = getFileList(inpath);

//Open every image in the inpath
print("Batch analysis comment: " + batchcomment+"\n");
for (i = 0; i < list.length; i++){
//for (i = 0; i < 2; i++){ //Short loop for debugging or validation

	//clear warnings
	curvewarning=""; satwarning=""; spixelwarning="";
	
	if (endsWith(list[i],".tif")){
	run("Bio-Formats Windowless Importer", "open=["+inpath + list[i]+"]");
	title = getInfo("image.title");
	newtitle = replace(title,inpath,"");
	//for some OS the path gets added to the image title
	newtitle = replace(replace(newtitle,"[",""),"]","");
	newtitle = replace(replace(newtitle,"(",""),")","");
	rename(newtitle);
	title = getInfo("image.title");
	
	//Check to see if there are 2 images
	getDimensions(width, height, channels, slices, frames);
	if (channels==2 || frames==2 || slices==2) {
		addtocomment="";		
		
		//CHECK SIZE OF IMAGE, CROP IF NEEDED
	 	 imheight = getHeight();
    	 imwidth = getWidth();
    	 getPixelSize(unit, pixelWidth, pixelHeight);
    	 pixelWidthnm = pixelWidth*1000;
    	 imbitdepth = bitDepth();
    	
   
   	   		if (imheight<imwidth) {imdim = imheight;}
  	    	else { imdim = imwidth;}
      		

      		if (imdim>=256) targetsize = 256;
      		if (imdim>=512) targetsize = 512;
      		if (imdim>=1024) targetsize = 1024;
      		if (imdim>=2048) targetsize = 2048;
      		
      		//targetsize = 1024; addtocomment=" Cropped to 1024"; //Over-ride size choice
      
      		makeRectangle((imwidth-targetsize)/2, (imheight-targetsize)/2, targetsize, targetsize);
    		run("Crop");
    		
    		//test with binned images
    		//run("Bin...", "x=2 y=2 bin=Average"); addtocomment=" With 2x2 binning"; getPixelSize(unit, pixelWidth, pixelHeight); pixelWidthnm = pixelWidth*1000;
    		
    		selectWindow(title);
    		getDimensions(width, height, channels, slices, frames);	
   		
   		if (channels==2) {
   		run("Split Channels");
		plugintxt= "image_1=[C1-" + title + "] image_2=[C2-" + title + threshtoken;
		plugintxt2= "image_1=[C1-" + title + "] image_2=[C2-" + title + threshtoken2;
		plugintxt3= "image_1=[C1-" + title + "] image_2=[C2-" + title + threshtoken3;
		frcplottitle="FRC Of C1-" + title;
		image1="C1-" + title; image2="C2-" + title;
		
		//image1=getTitle();
		selectWindow(image1); run("Select All");
		roiManager("Add"); roiManager("Select", roiManager("Count")-1);
		run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
		roiManager("Measure"); selectWindow("Results");
		orgmaxsignal = Table.get("Max",Table.size-1); //print(orgmaxsignal);
		run("Clear Results"); if (roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
		//print(orgmaxsignal);
		
		selectWindow(image2); run("Select All");
		roiManager("Add"); roiManager("Select", roiManager("Count")-1);
		run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
		roiManager("Measure"); selectWindow("Results");
		orgmaxsignal2 = Table.get("Max",Table.size-1);
		run("Clear Results"); if (roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
		
			//Test if this is a signed image type, convert if needed.
			if (calibrate(255)<0){
				selectWindow(image1); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
				selectWindow(image2); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
				addtocomment=" Signed image type detected. Converted to 8-bit with LUT applied.";
			}
   		}
   		
   		else{
   					orgtitle=title;
   					title=replace(title,".tif","");
   			   		run("Stack to Images");
   					openWindows = getList("image.titles");
   					selectWindow(openWindows[0]);
   					rename(orgtitle);
   					title=orgtitle;
   					plugintxt= "image_1=[" + orgtitle + "] image_2=[" + openWindows[1] + threshtoken;
   					plugintxt2= "image_1=[" + orgtitle + "] image_2=[" + openWindows[1] + threshtoken2;
   					plugintxt3= "image_1=[" + orgtitle + "] image_2=[" + openWindows[1] + threshtoken3;
   					frcplottitle="FRC Of " + orgtitle;
   					image1=orgtitle; image2=openWindows[1];
   					
   		//image1=getTitle();
		selectWindow(image1); run("Select All");
		roiManager("Add"); roiManager("Select", roiManager("Count")-1);
		run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
		roiManager("Measure"); selectWindow("Results");
		orgmaxsignal = Table.get("Max",Table.size-1); //print(orgmaxsignal);
		run("Clear Results"); if (roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
		//print(orgmaxsignal);
		
		selectWindow(image2); run("Select All");
		roiManager("Add"); roiManager("Select", roiManager("Count")-1);
		run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
		roiManager("Measure"); selectWindow("Results");
		orgmaxsignal2 = Table.get("Max",Table.size-1);
		run("Clear Results"); if (roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
   					
   					if (calibrate(255)<0){
						selectWindow(image1); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
						selectWindow(image2); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
						addtocomment=" Signed image type detected. Converted to 8-bit with LUT applied.";
					}
   		}
   		
   		
   		
   		
   		plugintxts= newArray(plugintxt, plugintxt2, plugintxt3);
		selectWindow("RBP-Results");
		lastRow=Table.size;

		
		p= 0;
    		run("FRC Calculation...", plugintxts[p]);
    		
			if (p==0){
			//when running the fixed 1/7 threshold,
			
			openWindows = getList("image.titles");
			//Extract the FRC threshold
			selectWindow("FRC Results");
			resolution = (Table.get("FRC [Fixed 1/7] Calibrated [micron]", Table.size-1)*1000);
			
			print("Resolution is "+resolution);
			if(isNaN(resolution)){
				doimageconversion=1;
				
				close(frcplottitle);	
				selectWindow(image1); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
				selectWindow(image2); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
				addtocomment=" NaN result detected. Converted to 8-bit with LUT applied.";
				print(addtocomment);

				run("FRC Calculation...", plugintxt);
				resolution = (Table.get("FRC [Fixed 1/7] Calibrated [micron]", Table.size-1)*1000);
				print("Resolution is now "+resolution);
			}

			
			selectWindow(frcplottitle);	
			
//*************** Curve fitting the FRC output plot
// run this after running the FRC plugin. make sure the FRC plot is the active selected window
Plot.getValues(xpoints, ypoints);
// for loop to keep values over threshold, maybe after plateau too?
//RodbardEquation = "y = d+(a-d)/(1+pow((x/c),b))"; // the Rodbard formula is a "downhill" sigmoidal shaped plot, also built-in to the curve fitting GUI
RodbardEquation = "y = 1/(1+pow((x/a),b))";
Fit.doFit(RodbardEquation,xpoints, ypoints);
Array.getStatistics(ypoints, min, max, mean, stdDev);
//print(mean);
Fit.plot; // this plots the fit and the data... remove if the additional plot is annoying!
// the parameters of the fit can be called with Fit.p(n)
// you can also just use these variables to populate the table / results table if that's easier
a = Fit.p(0); // a: upper asymptote: should be close to 1, we could also fix it to 1 in the equation
b = Fit.p(1); // b: slope factor - not sure about this with regards to FRC measurements
//c = Fit.p(2); // c: x value where the correlation value is half the upper asymptote 
//d = Fit.p(3); // d: the lower asymptote, ideally close to 0, (HWB Oct 30: this value ends up being out of range, but once fixed should be added as lower asymptote
r_squared = Fit.rSquared; //(HWB Oct 30: this gets added to the results table at a later, with the key-value pairs
close("y = 1/(1+pow((x/a),b))");
//**********************

			//when running the fixed 1/7 threshold, save this plot and calculate SNR
			selectWindow(frcplottitle);
			saveAs("PNG",outpath+"Curves/"+frcplottitle);
			//rename(frcplottitle);
			
			
			noisethresholdfreq = 1/Table.get("FRC [Fixed 1/7]",Table.size-1);

			//Measure the signal in the image
			snrtitle1=openWindows[0];	
			selectWindow(snrtitle1);
			setOption("ScaleConversions", true);run("8-bit");
			run("Select All");
			roiManager("Add"); roiManager("Select", roiManager("count")-1);
			run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
			roiManager("Measure");
			selectWindow("Results");
			signal = Table.get("IntDen",Table.size-1);
			

			//Measure the signal in the second image for bleaching calculation
			snrtitle2=openWindows[1];	
			selectWindow(snrtitle2);
			setOption("ScaleConversions", true);run("8-bit");
			roiManager("Select", roiManager("count")-1);
			roiManager("Measure");
			selectWindow("Results");
			signal2 = Table.get("IntDen",Table.size-1);
			
			//Measure 8-bit Resolution
			plugintxt= "image_1=[" + snrtitle1 + "] image_2=[" + snrtitle2 + threshtoken;
			run("FRC Calculation...", plugintxt);
			resolution8bit = (Table.get("FRC [Fixed 1/7] Calibrated [micron]", Table.size-1)*1000);
			frcplottitle="FRC Of " + snrtitle1;
			selectWindow(frcplottitle);	
			
			//*************** Curve fitting the FRC output plot
			// run this after running the FRC plugin. make sure the FRC plot is the active selected window
			Plot.getValues(xpoints, ypoints);
			// for loop to keep values over threshold, maybe after plateau too?
			//RodbardEquation = "y = d+(a-d)/(1+pow((x/c),b))"; // the Rodbard formula is a "downhill" sigmoidal shaped plot, also built-in to the curve fitting GUI
			RodbardEquation = "y = 1/(1+pow((x/a),b))";
			Fit.doFit(RodbardEquation,xpoints, ypoints);
			Array.getStatistics(ypoints, min, max, mean, stdDev);
			//print(mean);
			Fit.plot; // this plots the fit and the data... remove if the additional plot is annoying!
			// the parameters of the fit can be called with Fit.p(n)
			// you can also just use these variables to populate the table / results table if that's easier
			a = Fit.p(0); // a: upper asymptote: should be close to 1, we could also fix it to 1 in the equation
			b = Fit.p(1); // b: slope factor - not sure about this with regards to FRC measurements
			//c = Fit.p(2); // c: x value where the correlation value is half the upper asymptote 
			//d = Fit.p(3); // d: the lower asymptote, ideally close to 0, (HWB Oct 30: this value ends up being out of range, but once fixed should be added as lower asymptote
			r_squared8bit = Fit.rSquared; //(HWB Oct 30: this gets added to the results table at a later, with the key-value pairs
			close("y = 1/(1+pow((x/a),b))");
			//**********************


			//FFT the first image of the FRC pair
			selectWindow(snrtitle1); run("FFT"); fft_im="FFT of "+title;
			run("Duplicate...", " "); run("Enhance Contrast", "saturated=0.35"); saveAs("PNG",outpath+"FFTs/"+fft_im+"-1.png"); close(fft_im+"-1.png");
			getDimensions(width, height, channels, slices, frames);
			freqperpx=0.5/(width/2);
			originpx_x=width/2;
			originpx_y=height/2;
			filterwidth = (noisethresholdfreq/freqperpx)*2;
			makeOval(originpx_x-filterwidth/2, originpx_y-filterwidth/2, filterwidth, filterwidth);

			//Remove the correlated frequencies from the FFT, then inverse FFT and calculate noise (integrated density)
			run("Clear", "slice");
			run("Inverse FFT");ifft_im="Inverse FFT of "+snrtitle1; 
			roiManager("Select", roiManager("count")-1);
			roiManager("Measure");
			selectWindow("Results");
			noise = Table.get("IntDen",Table.size-1);

			//Calculate SNR and bleaching
			SNR=signal/noise; if (isNaN(resolution)){SNR="NaN";}
			bleaching = (1-signal2/signal)*100;
			
			//close fft images and clear ROI manager
			close(ifft_im); close(fft_im); 
			roiManager("Deselect"); roiManager("Delete");
			close("Results");
			}
			
			close(frcplottitle +".png");
			selectWindow("FRC Results");
			label=Table.getString("Label");
			frcpx=Table.get(threshHeaders[p]);
			frccal=Table.get(threshHeadersCal[p]);
			close("FRC Results");
			selectWindow("RBP-Results");
			Table.set("Label",lastRow, label);
			Table.set(threshHeaders[p],lastRow, frcpx);
			Table.set(threshHeadersCal[p],lastRow, frccal);
		//}//close for loop for FRC calc

		//measure percent saturated pixels in the first image of the pair
		run("Bio-Formats Windowless Importer", "open=["+inpath + list[i]+"]");
		rename("sat");
		makeRectangle((imwidth-targetsize)/2, (imheight-targetsize)/2, targetsize, targetsize);
    	run("Crop");
		//run("Split Channels");
		run("Stack to Images");
			if (calibrate(255)<0){
				selectWindow("sat-0001"); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
				selectWindow("sat-0002"); run("Enhance Contrast...", "saturated=0.00001 process_all"); run("8-bit");  
			}
			
		selectWindow("sat-0001"); 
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
		
		//measure percent saturated pixels in the second image of the pair
		selectWindow("sat-0002"); 
		run("Select All");
		roiManager("Add"); roiManager("Select", roiManager("Count")-1);
		run("Set Measurements...", "area mean min integrated median redirect=None decimal=3");
		roiManager("Measure");
		selectWindow("Results");
		maxsignal2 = Table.get("Max",Table.size-1);
		run("Clear Results"); if (roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
		intthresh = maxsignal2;
		run("Duplicate...", " "); rename("satmask2"); resetMinAndMax; 
		setThreshold(intthresh, intthresh, "raw");
		setOption("BlackBackground", true);
		run("Convert to Mask", "background=Dark only black create");
		run("Analyze Particles...", "clear summarize slice");
		selectWindow("Summary");
		perSatPx2=Table.get("%Area",Table.size-1);
		close("satmask2");
		

		
		run("Clear Results"); if(roiManager("Count")>0){roiManager("Deselect"); roiManager("Delete");}
		
		//Add QC values to the results table
		selectWindow("RBP-Results");
		mmtInd=Table.size-1;
		Table.set("ImageName",mmtInd,title);
		Table.set("ImBitDepth",mmtInd,imbitdepth);
		Table.set("Max Intensity Image1", mmtInd,orgmaxsignal);
		Table.set("Max Intensity Image2", mmtInd,orgmaxsignal2);
		Table.set("FrameSize",mmtInd,width);
		Table.set("PixelSize",mmtInd,pixelWidthnm);
		Table.set("Resolution [nm]",mmtInd,resolution);
		Table.set("Fit R-squared", mmtInd, r_squared);
		Table.set("% Saturation Image1", mmtInd,perSatPx1);
		Table.set("% Saturation Image2", mmtInd,perSatPx2);
		Table.set("Max Intensity Image1", mmtInd,maxsignal);
		Table.set("Max Intensity Image2", mmtInd,maxsignal2);
		
		Table.set("8 bit Resolution [nm]",mmtInd,resolution8bit);
		Table.set("8 bit Fit R-squared", mmtInd, r_squared8bit);
		
		Table.set("SNR", mmtInd, SNR);
		Table.set("% Intensity Difference", mmtInd, bleaching);
		
		

		Table.set("Mag",mmtInd,extractedMag);
		Table.set("NA",mmtInd,extractedNA);
		Table.set("Immersion", mmtInd,immersion);
		Table.set("Technique",mmtInd,technique);
		selectWindow("RBP-Results");
				
				//Confocal CLSM image QC - pixel size, curve fit, and expected limit
				spixelwarning="";
				curvewarning="";
				resolutionLimitCheck="";
				if (matches(Table.getString("Technique",mmtInd),"Confocal CLSM")){
					if (r_squared < 0.990) {curvewarning = " Suspicious Curve, R squared < 0.990 -";}
					if (Table.get("NA",mmtInd)>0){
						if (Table.get("PixelSize",mmtInd)<(50/Table.get("NA",mmtInd))){spixelwarning = " Pixel size too small -";}
						if (Table.get("PixelSize",mmtInd)>(150/Table.get("NA",mmtInd))){spixelwarning = " Pixel size too large -";}
						if (r_squared < 0.990) {curvewarning = " Suspicious Curve, R squared < 0.990 -";}
						if (Table.get("Resolution [nm]", mmtInd)<expectedConfocalLimit){resolutionLimitCheck = "Super-resolution value CHECK IMAGES AND CURVES ";}
					}
					else { addtocomment = addtocomment + " Objective NA is undefined, pixel size has not been checked for oversampling  -";}
				}
		
				//STED image QC - pixel size and expected limit	
				if (matches(Table.getString("Technique",mmtInd),"STED")){
					//if (Table.get("PixelSize",mmtInd)<9){spixelwarning = " Pixel size too small -";}
					if (Table.get("PixelSize",mmtInd)<(Table.get("Resolution [nm]",mmtInd)/10)){addtocomment = addtocomment + " Pixel size too small -";}
					if (Table.get("Resolution [nm]", mmtInd)<expectedSTEDlimit){resolutionLimitCheck = "Very high resolution value CHECK IMAGES AND CURVES ";}
				}
				
				
				if (Table.get("PixelSize",mmtInd)<(Table.get("Resolution [nm]",mmtInd)/10)){spixelwarning = " Pixel size too small.";}

				//Add warnings to table
				Table.set("Warnings", mmtInd, ""+ satwarning + curvewarning + spixelwarning); 
				print(title + " Resolution: "+ resolution+ " nm, Warnings: "+ satwarning + curvewarning + spixelwarning);
				//Add date to table
				datestring="RBPstyle Ver2026Dec20 "+year+"-"+month+1+"-"+dayOfMonth;
				Table.set("Analysis Date", mmtInd, datestring);
				
				newcomment = batchcomment + addtocomment;
				Table.set("Comment",mmtInd,newcomment);
				warningsstring=Table.getString("Warnings", mmtInd);

    	openWindows = getList("image.titles");
    	for (g = 0; g < openWindows.length; g++){
    		close( openWindows[g]);
		}
	} 
	else { close(title); print("File " + title + " does not contain 2 images for correlation.");}
} //All images measured
} //All filenames have been considered

selectWindow("RBP-Results"); Table.deleteRows(0, 0); saveAs("Results", outpath+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_RBPstyle-Results.csv");
print("\nResults are stored in " + outpath);
selectWindow("Log"); 
saveAs("Text", outpath+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_Log.txt");
//close(year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_RBPstyle-Results.csv");
close("*");
close("Summary");

setBatchMode(false);

