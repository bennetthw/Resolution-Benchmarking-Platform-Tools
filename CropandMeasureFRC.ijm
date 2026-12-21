//Version 2026Dec20
//This Fiji/ImageJ macro performs FRC measurements for specific sub-regions of an image by doing the following:
//Saves all ROIs in the ROI manager as a zip file,
//Uses these ROIs to crop and measure the resolution by 2-FRC, PTBIOP must be added as an ImageJ update site.
//FRC results are saved as a results table. 
//An image of each cropped ROI is also saved.
//For Resolution Benchmarking Paper Extended Data Fig 1c cropped images, these ROIs were all specified to be 128x128px
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548


//INSTRUCTIONS:
//Start with one image open/selected,
//Each ROI must be a square power of 2 for FRC), 
//Use the ROI Manager --> More --> Specify tool to create the first ROI.
//Select this ROI from the Manager, reposition it then "Update" it in the manager.
//To add more ROIs of the same size reposition then "Add" the new position to the ROI Manager.
//Before you "Run" this macro, the ROI manager should contain all the ROIs for cropping specific regions.



outpath = 0;

//OPTION 1. Hardcode the location where the .tif files produced from this macro should be saved.
//uncomment the line below, and edit it to use. (Remove "//" before line to uncomment)
//outpath = "[Replace this with the path for where the images should be stored, example: /Users/AmazingMicroscopist/Documents/ImAnalysis/CroppedIms/";
//**********************************************

//OPTION 2. A file dialog will pop-up asking where the files generated from running this macro should be stored
if (outpath == 0){
	print("Choose a location to store your results, this should NOT be the same folder containing your images. A new one can also be made."); 
	outpath = getDirectory("Choose a location to store your results, this should NOT be the same folder containing your images"); print("Images are stored in "+outpath);
	print("If you recieve an error while running this option, likely windows has the slashes in the directory formatted incorrectly. Copy the path from the line above and paste it into Option 1 in the Macro.");
}//**********************************************



title = getInfo("image.title");
print(title);

roiManager("Deselect");
roiManager("Save",outpath+title+"-ROIset.zip");
print("ROI zip file saved as: "+outpath+title+"-ROIset.zip");


FRCResultsTableName="FRC Macro Results"; Table.create(FRCResultsTableName); Table.set("Label",0,title);

thresh="Fixed 1/7";
threshtoken= "] resolution=[Fixed 1/7] ";  threshHeader="FRC [Fixed 1/7]"; threshHeaderCal="FRC [Fixed 1/7] Calibrated [micron]";


for (i=0;i<roiManager("count");i++){
	selectWindow(title);
	roiManager("Select", i);
run("Duplicate...", "title=ROI"+i+" duplicate");
saveAs("Tiff", outpath+title+"ROI"+i+".ome.tf8");

rename("ROI"+i);

run("Split Channels");
		plugintxt= "image_1=[C1-ROI"+i+ "] image_2=[C2-ROI"+i + threshtoken;
		frcplottitle="FRC Of C1-ROI"+i;
		run("FRC Calculation...", plugintxt);

		selectWindow("FRC Results");
		resolution = (Table.get("FRC [Fixed 1/7] Calibrated [micron]", Table.size-1)*1000);
			
		selectWindow("FRC Macro Results");
		Table.set("Image",i,title);
		Table.set("ROI",i,i);
		Table.set("Resolution [nm]",i,resolution);
		//selectWindow(image1);
		close("C1-ROI"+i);
		//selectWindow(image2);
		close("C2-ROI"+i);
}

getDateAndTime(year, month, dayOfWeek, dayOfMonth, hour, minute, second, msec);
if (dayOfMonth <=9){ dayOfMonth = "0"+dayOfMonth;}
close("FRC Results");
selectWindow("FRC Macro Results");
saveAs("Results", outpath+title+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_FRCmacroResults.csv");
print("FRC results have been saved as: "+outpath+title+year+"-"+month+1+"-"+dayOfMonth+"-T"+hour+"-"+minute+"_FRCmacroResults.csv");
