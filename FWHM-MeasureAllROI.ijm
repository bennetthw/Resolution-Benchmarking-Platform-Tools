//Version 2026Dec20
//This Fiji/ImageJ macro performs FWHM measurements for line profiles across an image by doing the following:
//Saves all ROIs in the ROI manager as a zip file.
//Uses these ROIs to make a line profile plot.
//Fits to a gaussian.
//Calculates FWHM for the gaussian fit, saves as a results table. 
//Used for Resolution Benchmarking Paper Figure 1c-d and Extended Data Fig 1g.
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548

//INSTRUCTIONS:
//Start with an image open. 
//Annotate the image with lines through the structures for which FWHM is to be measured.
//For resolution benchmarking, these should be sub-resolution structures that are well separated from other structures, and unlikely (based on size/brightness) to be doublet or larger clump.
//Results will need to be further filtered to correct fitting errors: remove results that are orders of magnitude too large.

outpath = 0;

//OPTION 1. Hardcode the location where the files produced from this macro should be saved.
//uncomment the line below, and edit it to use. (Remove "//" before line to uncomment)
//outpath = "[Replace this with the path for where the files should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/FWHM/";
//**********************************************

//OPTION 2. A file dialog will pop-up asking where the files generated from running this macro should be stored
if (outpath == 0){
	print("Choose a location to store your results. A new one can also be made."); 
	outpath = getDirectory("Choose a location to store your results, this should NOT be the same folder containing your images"); print("Images are stored in "+outpath);
	print("If you recieve an error while running this option, likely windows has the slashes in the directory formatted incorrectly. Copy the path from the line above and paste it into Option 1 in the Macro.");
}//**********************************************



title = getInfo("image.title"); print(title);

roiManager("Deselect"); roiManager("Save",outpath+title+"-ROIset.zip");

FWHMResultsTableName="FWHM Results"; Table.create(FWHMResultsTableName); Table.set("Label",0,"Results-"+title);


for (i=0;i<roiManager("count");i++){

//i=29; title = getInfo("image.title");FWHMResultsTableName="FWHM Results"; Table.create(FWHMResultsTableName); Table.set("Label",0,"Results-"+title);//uncomment for debugging
selectImage(title);
roiManager("Select", i);
//roiManager("Set Line Width", 2);
run("Plot Profile");
Plot.getValues(xpoints, ypoints);
close();

GaussianEquation = "y = a + (b-a)*exp(-(x-c)*(x-c)/(2*d*d))";
Fit.doFit(GaussianEquation,xpoints, ypoints);


a = Fit.p(0); // a offset
b = Fit.p(1); // b amplitude
c = Fit.p(2); // c center
d = Fit.p(3); // d standard deviation

//i=0; //uncomment when validating by running macro line by line
print("i = "+i+", a = "+a+", b = "+b + ", c = "+c + ", d = "+d);

selectWindow(FWHMResultsTableName);
Table.set("Label",i+1,i);
Table.set("a offset",i+1,a);
Table.set("b amplitude",i+1,b);
Table.set("c center",i+1,c);
Table.set("d standard deviation",i+1,d);
Table.set("FWHM",i+1,abs(d*2.35)); //depending on the direction of the ROI, the results may be positive or negative, so the absolute value is reported.
}

getDateAndTime(year, month, dayOfWeek, dayOfMonth, hour, minute, second, msec);
if (dayOfMonth <=9){ dayOfMonth = "0"+dayOfMonth;}
selectWindow(FWHMResultsTableName);
saveAs("Results", outpath+title+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_FWHMmacroResults.csv");
print("FWHM results have been saved as: "+outpath+title+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_FWHMmacroResults.csv");
print("Results will need to be further filtered to correct fitting errors: remove results that are orders of magnitude too large.");
