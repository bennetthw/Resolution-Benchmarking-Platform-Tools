//Version 2026Dec20
//This Fiji/ImageJ Macro subsamples the centre of images 2048x2048px or larger into:
//- a single 2048x2048px image,
//- a single 1024px image, 
//- 9 512px images, 
//- and 36 256px images.

//This macro was used to measure resolution in subsamples images, as in Extended Data Fig. 7 of the Resolution Benchmarking Platform paper, in preparation 2026
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548

//INSTRUCTIONS:
//Start with all the images to be sampled open in Fiji
//The code can be run as is. Try that first. 
//If an error is encountered, or it would be more convenient to hardcode the "outpath" where the subsampled images will be stored, then consider "OPTION 1." below.


setBatchMode(true);
outpath = 0;

//OPTION 1. Hardcode the location where the .tif files produced from this macro should be saved.
//uncomment the line below, and edit it to use. (Remove "//" before line to uncomment)
//outpath = "[Replace this with the path for where the images should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/power2subsampledIms/";
//**********************************************

//OPTION 2. A file dialog will pop-up asking where the files generated from running this macro should be stored
if (outpath == 0){
	print("Choose a location to store your results, this should NOT be the same folder containing your images. A new one can also be made."); 
	outpath = getDirectory("Choose a location to store your results, this should NOT be the same folder containing your images"); print("Images are stored in "+outpath);
	print("If you recieve an error while running this option, likely windows has the slashes in the directory formatted incorrectly. Copy the path from the line above and paste it into Option 1 in the Macro.");
}//**********************************************



File.makeDirectory(outpath); 

//OPTION 3. Instead of starting with all the images open, open them from a specified folder.
//There are three lines at the bottom of the macro that will also need to be uncommented.
//inpath = "[Replace this with the path for where the images to subsampled should be opened from, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/ToMeasure/";
//list = getFileList(inpath); print("Number of images to sample: "+list.length);
//for (i = 0; i < list.length; i++){
	//print("Current image: "+list[i]);
	//open(inpath + list[i]);
    //Ext.openImagePlus(inpath + list[i]);
       
openWindows = getList("image.titles");
for (j = 0; j < openWindows.length; j++){
	print(openWindows[j]);
	selectImage(openWindows[j]);
	title = getInfo("image.title");
	//title = replace(title, inpath, outpath); //This is sometimes required for operating systems where the image file path is added to the image window name in Fiji
	
	imheight = getHeight();
    imwidth = getWidth();
    
    targetsize=2048;
	title2048 = replace(title, ".", "-2048.");
	run("Duplicate...", "duplicate");
	makeRectangle((imheight-targetsize)/2, (imwidth-targetsize)/2, targetsize, targetsize);
  	run("Crop");
	rename(title2048);
	saveAs("Tiff", outpath+ title2048);
	close(title2048);

	
	targetsize=1024;
	title1024 = replace(title, ".", "-1024.");
	selectWindow(title);
	run("Duplicate...", "duplicate");
	rename(title1024);
	selectWindow(title1024);
	makeRectangle((imheight-targetsize)/2, (imwidth-targetsize)/2, targetsize, targetsize);
  	run("Crop");
  	saveAs("Tiff", outpath+title1024);
	close(title1024);
    	
  	maxtiles=3; //number of ROIs in a row or column
	targetsize=512; //pixel height and width of the ROI
	for (k = 0; k < maxtiles; k++){
		tilecol=k;
		for (l = 0; l < maxtiles; l++){
			tilerow = l;
			title512 = replace(title, ".", "-512-"+tilecol+"-"+tilerow+".");
			selectWindow(title);
			run("Duplicate...", "duplicate");
			rename(title512);
			selectWindow(title512);
      		makeRectangle((imheight-targetsize*maxtiles)/2+tilecol*targetsize, (imwidth-targetsize*maxtiles)/2+tilerow*targetsize, targetsize, targetsize);
    		run("Crop");
    		saveAs("Tiff", outpath+title512);
			close(title512);
		}
	}
	
	maxtiles=6; //number of ROIs in a row or column
	targetsize=256; //pixel height and width of the ROI
	for (k = 0; k < maxtiles; k++){
		tilecol=k;
		for (l = 0; l < maxtiles; l++){
			tilerow = l;
			titlesub = replace(title, ".", "-"+targetsize+"-"+tilecol+"-"+tilerow+".");
			selectWindow(title);
			run("Duplicate...", "duplicate");
			rename(titlesub);
			selectWindow(titlesub);
      		makeRectangle((imheight-targetsize*maxtiles)/2+tilecol*targetsize, (imwidth-targetsize*maxtiles)/2+tilerow*targetsize, targetsize, targetsize);
    		run("Crop");
    		saveAs("Tiff", outpath+titlesub);
			close(titlesub);
		}
	}
    //close(title); //Uncomment if using OPTION 3
}        
//} //Uncomment if using OPTION 3
//close("*"); //Uncomment if using OPTION 3


setBatchMode(false);
       
