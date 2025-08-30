clc
clear all
close all

%host
I=imread('Lena.png');
figure;
imshow(I);
title('Original color image');
alpha= input('The alpha Value = ');

%

red1=I(:,:,1);
green1=I(:,:,2);
blue1=I(:,:,3);
[h_LL1,h_LH1,h_HL1,h_HH1]=dwt2(red1,'haar');
[h_LL2,h_LH2,h_HL2,h_HH2]=dwt2(green1,'haar');
[h_LL3,h_LH3,h_HL3,h_HH3]=dwt2(blue1,'haar');
p= size(h_LL1);
[U_imgr1,S_imgr1,V_imgr1]= svd(h_LL1);
[U_imgg1,S_imgg1,V_imgg1]= svd(h_LL2);
[U_imgb1,S_imgb1,V_imgb1]= svd(h_LL3);
%

% [h_LL,h_LH,h_HL,h_HH]=dwt2(I,'haar');
% img=h_LL;
% red1=img(:,:,1);
% green1=img(:,:,2);
% blue1=img(:,:,3);
% [U_imgr1,S_imgr1,V_imgr1]= svd(red1);
% [U_imgg1,S_imgg1,V_imgg1]= svd(green1);
% [U_imgb1,S_imgb1,V_imgb1]= svd(blue1);

%watermark

I_w=imread('Peugeot_logo.png');


%
red2=I_w(:,:,1);
green2=I_w(:,:,2);
blue2=I_w(:,:,3);
I1_w= imresize(red2,p);
I2_w= imresize(green2,p);
I3_w= imresize(blue2,p);
I_w_resize=cat(3,I1_w,I2_w,I3_w);
figure;
imshow(I_w_resize);
title('Watermark image');
[U_imgr2,S_imgr2,V_imgr2]= svd(double(I1_w));
[U_imgg2,S_imgg2,V_imgg2]= svd(double(I2_w));
[U_imgb2,S_imgb2,V_imgb2]= svd(double(I3_w));
%

% [w_LL,w_LH,w_HL,w_HH]=dwt2(I_w,'haar');
% img_wat=w_LL;
% red2=img_wat(:,:,1);
% green2=img_wat(:,:,2);
% blue2=img_wat(:,:,3);
% [U_imgr2,S_imgr2,V_imgr2]= svd(red2);
% [U_imgg2,S_imgg2,V_imgg2]= svd(green2);
% [U_imgb2,S_imgb2,V_imgb2]= svd(blue2);

% watermarking

S_wimgr=S_imgr1+(alpha*S_imgr2);
S_wimgg=S_imgg1+(alpha*S_imgg2);
S_wimgb=S_imgb1+(alpha*S_imgb2);

newhost_LL1 = U_imgr1*S_wimgr*V_imgr1';
newhost_LL2 = U_imgg1*S_wimgg*V_imgg1';
newhost_LL3 = U_imgb1*S_wimgb*V_imgb1';

I_O1=idwt2(newhost_LL1,h_LH1,h_HL1,h_HH1,'haar');
I_O2=idwt2(newhost_LL2,h_LH2,h_HL2,h_HH2,'haar');
I_O3=idwt2(newhost_LL3,h_LH3,h_HL3,h_HH3,'haar');

wimg=cat(3,I_O1,I_O2,I_O3);


%output

imwrite(uint8(wimg),'Watermarked.png');
figure;imshow(uint8(wimg));title('Watermarked Image');

[R,C]=size(I);
MXN=R*C;
%MSE_in_image=sum(sum(((uint8(wimg))-(I)).^2))/MXN;
MSE_in_image=sum(sum((double(I)-(wimg)).*(double(I)-(wimg))))/MXN;
PSNR_in_image=10*log10(255^(2)/MSE_in_image)
SSIM=ssim(uint8(wimg),I)

%extraction
tic
red3=wimg(:,:,1);
green3=wimg(:,:,2);
blue3=wimg(:,:,3);
[wm_LL1,wm_LH1,wm_HL1,wm_HH1]=dwt2(red3,'haar');
[wm_LL2,wm_LH2,wm_HL2,wm_HH2]=dwt2(green3,'haar');
[wm_LL3,wm_LH3,wm_HL3,wm_HH3]=dwt2(blue3,'haar');

[U_imgr3,S_imgr3,V_imgr3]= svd(wm_LL1);
[U_imgg3,S_imgg3,V_imgg3]= svd(wm_LL2);
[U_imgb3,S_imgb3,V_imgb3]= svd(wm_LL3);

S_ewatr=(S_imgr3-S_imgr1)/alpha;
S_ewatg=(S_imgg3-S_imgg1)/alpha;
S_ewatb=(S_imgb3-S_imgb1)/alpha;

ewatr = U_imgr2*S_ewatr*V_imgr2';
ewatg = U_imgg2*S_ewatg*V_imgg2';
ewatb = U_imgb2*S_ewatb*V_imgb2';

ewat=cat(3,ewatr,ewatg,ewatb);

figure;imshow(uint8(ewat));
imwrite(uint8(ewat),'EWatermark.png');title('Extracted Watermark');
toc
[R,C]=size(I1_w);
MXN=R*C;
% MSE_in_watermark=sum(sum(((I3_w)-(uint8(ewat))).^2))/MXN
% PSNR_in_watermark=10*log10(255^(2)/MSE_in_watermark)
NC=normxcorr2(uint8(ewatb),I3_w);
[max_NC, imax]= max(abs(NC(:)));
max_NC
