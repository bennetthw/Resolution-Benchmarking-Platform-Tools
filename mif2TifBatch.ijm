//Version 2026Dec20
//This Fiji/ImageJ macro exports images from multi-image-file (MIF) formats such as .lif files to single .tifs with no other processing steps.
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548

//Multiple MIF files can processed at the same time.
//The number of images that can be conveniently opened in a single MIF is limited to ~200. 
//Organize your images in their original file format to stay well below this limit.
//For tile scans, move unstitched images to a separate file if they are not needed at this stage.

//Put the multi-image format (MIF) files that you are working with in a single folder.
//When they open through the bio-formats importer window, select only the images that need to be exported.
//If the bio-formats importer does not open, it may be temporarily disabled from having run a windowless version.
//To enable it again, run it manually once: Plugins --> Bio-Formats --> Bio-Formats Importer --> select any file, close it, then run this macro again.

//Nothing needs to be edited in the macro directly. When you are ready, select "Run"!

setBatchMode(true); 

inpath = getDirectory("Choose the folder containing your original images in multi-image-formats");
outpath = getDirectory("Choose or make a folder to store your tifs for analysis");

list = getFileList(inpath);
File.makeDirectory(outpath); 


for (i = 0; i < list.length; i++){
	print(list[i]);
	open(inpath + list[i]);
       
	openWindows = getList("image.titles");
	for (j = 0; j < openWindows.length; j++){
		print(openWindows[j]);
		selectImage(openWindows[j]);
		title = getInfo("image.title");
		title = replace(title, inpath, "");
	saveAs("Tiff", outpath+title);
	close(title);
	}      
}
close("*");
setBatchMode(false);

print("Images are saved as .tif files in: "+outpath);
       
