//Version 2026Dec20
//This Macro adds ROIs to the ROI manager that will subsample an image in the following ways:
//- a single 1024x1024 ROI in the centre
//- 9 512x512 ROIs in the centre
//- 36 256x256 ROIs in the centre
//
//The starting image should be 1536x1536px or larger.
//These ROIs were used to visualize how images were subsampled using the Power2Subsample macro.
//As in Extended Data Fig. 7a of the Resolution Benchmarking Platform paper, in preparation 2026
//If you find this macro useful, please acknowledge Henrietta W. Bennett, ORCID: 0009-0008-8215-2548
	
	
//**********1-1024px**********************	
	title = getInfo("image.title");
	//title = replace(title, inpath, outpath);
	imheight = getHeight();
    imwidth = getWidth();
	targetsize=1024
	title1024 = replace(title, ".", "-1024.");
	selectWindow(title); //run("Duplicate...", "duplicate"); rename(title1024); selectWindow(title1024);
	makeRectangle((imheight-targetsize)/2, (imwidth-targetsize)/2, targetsize, targetsize)
	roiManager("Add");  	
  	
//**********9-512px**********************		
  	title = getInfo("image.title");
	imheight = getHeight();
    imwidth = getWidth();
  	maxtiles=3; //number of ROIs in a row or column
	targetsize=512; //pixel height and width of the ROI
	for (k = 0; k < maxtiles; k++){
		tilecol=k;
		for (l = 0; l < maxtiles; l++){
			tilerow = l;
			selectWindow(title);
      		makeRectangle((imheight-targetsize*maxtiles)/2+tilecol*targetsize, (imwidth-targetsize*maxtiles)/2+tilerow*targetsize, targetsize, targetsize);
    		roiManager("Add");
		}
	}
	
//**********36-256px**********************	
		title = getInfo("image.title");		
		imheight = getHeight();
	    imwidth = getWidth();		
		maxtiles=6; //number of ROIs in a row or column
		targetsize=256; //pixel height and width of the ROI
		for (k = 0; k < maxtiles; k++){
			tilecol=k;
			for (l = 0; l < maxtiles; l++){
				tilerow = l;
				selectWindow(title);
	      		makeRectangle((imheight-targetsize*maxtiles)/2+tilecol*targetsize, (imwidth-targetsize*maxtiles)/2+tilerow*targetsize, targetsize, targetsize);
	    		roiManager("Add");
			}
		}
	
  	
