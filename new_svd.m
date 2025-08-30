clc
close all

%host
alpha= input('The alpha Value = ');
rgbimage=imread('Lena.png');
figure;
imshow(rgbimage);
title('Original color image');
[h_LL,h_LH,h_HL,h_HH]=dwt2(rgbimage,'haar');
img=h_LL;
red1=img(:,:,1);
green1=img(:,:,2);
blue1=img(:,:,3);
[U_imgr1,S_imgr1,V_imgr1]= svd(red1);
[U_imgg1,S_imgg1,V_imgg1]= svd(green1);
[U_imgb1,S_imgb1,V_imgb1]= svd(blue1);

%watermark

rgbimage=imread('Peugeot_logo1.png');
figure;
imshow(rgbimage);
title('Watermark image');
[w_LL,w_LH,w_HL,w_HH]=dwt2(rgbimage,'haar');
img_wat=w_LL;
red2=img_wat(:,:,1);
green2=img_wat(:,:,2);
blue2=img_wat(:,:,3);
[U_imgr2,S_imgr2,V_imgr2]= svd(red2);
[U_imgg2,S_imgg2,V_imgg2]= svd(green2);
[U_imgb2,S_imgb2,V_imgb2]= svd(blue2);


% watermarking

S_wimgr=S_imgr1+(alpha*S_imgr2);
S_wimgg=S_imgg1+(alpha*S_imgg2);
S_wimgb=S_imgb1+(alpha*S_imgb2);


wimgr = U_imgr1*S_wimgr*V_imgr1';
wimgg = U_imgg1*S_wimgg*V_imgg1';
wimgb = U_imgb1*S_wimgb*V_imgb1';

wimg=cat(3,wimgr,wimgg,wimgb);
newhost_LL=wimg;

%output

rgb2=idwt2(newhost_LL,h_LH,h_HL,h_HH,'haar');
imwrite(uint8(rgb2),'Watermarked.png');
figure;imshow(uint8(rgb2));title('Watermarked Image');

[R,C]=size(rgbimage);
MXN=R*C;
MSE_in_image=sum(sum(((rgbimage)-(uint8(rgb2))).^2))/MXN
PSNR_in_image=10*log10(255^(2)/MSE_in_image)
SSIM=ssim(uint8(rgb2),rgbimage)
% SSIM=ssim(rgb2,rgbimage);

%watermarked

rgbimage=imread('watermarked.png');
% figure;
% imshow(rgbimage);
% title('Watermarked image');
[wm_LL,wm_LH,wm_HL,wm_HH]=dwt2(rgbimage,'haar');
img_w=wm_LL;
red3=img_w(:,:,1);
green3=img_w(:,:,2);
blue3=img_w(:,:,3);
[U_imgr3,S_imgr3,V_imgr3]= svd(red3);
[U_imgg3,S_imgg3,V_imgg3]= svd(green3);
[U_imgb3,S_imgb3,V_imgb3]= svd(blue3);



S_ewatr=(S_imgr3-S_imgr1)/alpha;
S_ewatg=(S_imgg3-S_imgg1)/alpha;
S_ewatb=(S_imgb3-S_imgb1)/alpha;

ewatr = U_imgr2*S_ewatr*V_imgr2';
ewatg = U_imgg2*S_ewatg*V_imgg2';
ewatb = U_imgb2*S_ewatb*V_imgb2';

ewat=cat(3,ewatr,ewatg,ewatb);

newwatermark_LL=ewat;

%output

rgb2=idwt2(newwatermark_LL,w_LH,w_HL,w_HH,'haar');
figure;imshow(uint8(rgb2));
imwrite(uint8(rgb2),'EWatermark.png');title('Extracted Watermark');