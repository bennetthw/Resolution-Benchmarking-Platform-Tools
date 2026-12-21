//Version 2026Dec20
//This Fiji/ImageJ macro loads, adjusts, and exports the adjusted images as .tifs 
//Saturation in the exported .tifs occurs at specific image gray values in the original data.
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548

//To reproduce the post acquisition image saturation levels in the Resolution Benchmarking Paper, in preparation Dec 2026, Extended Data Fig.8a-b
//The array used with 8bit images in the paper was: ceilings=newArray(255,200,150,100,50,20,2);
//To test other levels of saturation, edit the array called "ceilings"
//When you are ready, select "Run"! 
//You will be prompted to select a folder containing your images to saturate, and specify a folder where the saturated images should be stored.

setBatchMode(true); 
outpath=0; inpath=0;
//********** OPTION 1a. ADD YOUR PATHS HERE - make sure paths contain forward slashes "/"******************
//inpath = [Replace this with the path for where the files should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/ToMeasure/";
//outpath=[Replace this with the path for where the files should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/RBPstyleResults/";

//********* OPTION 1b. DEFINE PATHS WITH DIALOG WINDOWS ***********************************************************************
if (outpath==0 || inpath==0){
	print("Choose the folder containing your images for FRC analysis"); 
	inpath = getDirectory("Choose the folder containing your images for FRC analysis"); print(inpath);
	print("Choose a location to store your results, this should NOT be the same folder containing your images"); 
	outpath = getDirectory("Choose a location to store your results, this should NOT be the same folder containing your images"); print(outpath);
}
//*********************************************************************************************************************
print("\nIf you recieve an error opening the files, this is likely because the path contains backslashes instead of forward slashes. This happens on Windows machines. \nUse folder paths recorded in this log window to copy them directly into the macro (section 1a) then correct the back slashes to forward slashes.\nUncomment section 1a."); 


list = getFileList(inpath);
File.makeDirectory(outpath); 

//These are the pixel intensity thresholds used for saturating the images
ceilings=newArray(255,200,150,100,50,20,2);

for (i = 0; i < list.length; i++){
	print(list[i]);
	open(inpath + list[i]);
	title = getInfo("image.title");
	saveAs("Tiff", outpath+title);
	close("*");
	
	for (k = 0; k < ceilings.length; k++){
		open(outpath + title);
    	//run("Brightness/Contrast...");
    	Stack.setChannel(1);
		setMinAndMax(0, ceilings[k]);
		Stack.setChannel(2);
		setMinAndMax(0, ceilings[k]);
		run("Apply LUT","stack");  
   		newtitle = outpath + ceilings[k]+"ceil-"+title;
   		saveAs("Tiff", newtitle);
   		close("*");
	}    
}
close("*");
setBatchMode(false);
       
