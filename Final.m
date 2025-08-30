clc
close all

%gpo=rgb2gray(imread('Lena.png')); %load image into MATLAB
gpo=imread('Lena.png');
red1=gpo(:,:,1);
green1=gpo(:,:,2);
blue1=gpo(:,:,3);

figure, imshow(gpo), title('original image');
%get image dimensions
[r,c]= size(red1);
gpo31=double(red1); %convert to double precision
gpo32=double(green1); %convert to double precision
gpo33=double(blue1); %convert to double precision
%display image
axis off, axis equal
[m, n]=size(gpo31);
mn1=mean(gpo31,2); %compute row mean
mn2=mean(gpo32,2); %compute row mean
mn3=mean(gpo33,2); %compute row mean

X1=gpo31-repmat(mn1,1,n); %subtract row mean to obtain X
X2=gpo32-repmat(mn2,1,n); %subtract row mean to obtain X
X3=gpo33-repmat(mn3,1,n); %subtract row mean to obtain X

Z1=1/sqrt(n-1)*X1'; %create matrix, Z
covZ1=Z1' *Z1; %covariance matrix of Z
Z2=1/sqrt(n-1)*X2'; %create matrix, Z
covZ2=Z2' *Z2; %covariance matrix of Z
Z3=1/sqrt(n-1)*X3'; %create matrix, Z
covZ3=Z3' *Z3; %covariance matrix of Z

%%SVD

[U1,S1,V1]=svd(covZ1);
[U2,S2,V2]=svd(covZ2);
[U3,S3,V3]=svd(covZ3);
variances1=diag(S1).*diag(S1); %compute variances
variances2=diag(S2).*diag(S2); %compute variances
variances3=diag(S3).*diag(S3); %compute variances

%screen plot of variances
%figure,bar(variances1(1:30)),title('screen plot of variances')
%figure,bar(variances2(1:30)),title('screen plot of variances')
%figure,bar(variances3(1:30)),title('screen plot of variances')
%%Plot variances and cdf
VariancesCdf =0;
SumVariances1 = sum(variances1);
SumVariances2 = sum(variances2);
SumVariances3 = sum(variances3);

str11= sprintf(' i           VariancesCdf           variances(i)          VariancesCdf/SumVariances');
%disp(str11);
for i= 1:512
    VariancesCdf=VariancesCdf+variances1(i);
    str21=sprintf('%f    %f    %f    %f',i, VariancesCdf, variances1(i),VariancesCdf/SumVariances1);
    %disp(str21);
end

VariancesCdf =0;
str12= sprintf(' i           VariancesCdf           variances(i)          VariancesCdf/SumVariances');
%disp(str12);
for i= 1:512
    VariancesCdf=VariancesCdf+variances2(i);
    str22=sprintf('%f    %f    %f    %f',i, VariancesCdf, variances2(i),VariancesCdf/SumVariances2);
    %disp(str22);
end

VariancesCdf =0;
str13= sprintf(' i           VariancesCdf           variances(i)          VariancesCdf/SumVariances');
%disp(str13);
for i= 1:512
    VariancesCdf=VariancesCdf+variances3(i);
    str23=sprintf('%f    %f    %f    %f',i, VariancesCdf, variances3(i),VariancesCdf/SumVariances3);
    %disp(str23);
end

%%Extract first 40 principal components

PrinComps=40;
VV1=V1(:,1:PrinComps);
VV2=V2(:,1:PrinComps);
VV3=V3(:,1:PrinComps);
Y1=VV1'*X1; %project data onto PCs
Y2=VV2'*X2; %project data onto PCs
Y3=VV3'*X3; %project data onto PCs
ratio=256/(2*PrinComps+1); %compression ration
XX1=VV1*Y1; %convert back to original basis
XX2=VV2*Y2; %convert back to original basis
XX3=VV3*Y3; %convert back to original basis
XX1=uint8(XX1+repmat(mn1,1,n)); %add the row means back on
XX2=uint8(XX2+repmat(mn2,1,n)); %add the row means back on
XX3=uint8(XX3+repmat(mn3,1,n)); %add the row means back on
%figure, imshow(XX1), axis off, title('reconstructed image')
%figure, imshow(XX2), axis off, title('reconstructed image')
%figure, imshow(XX3), axis off, title('reconstructed image')
I=cat(3,XX1,XX2,XX3);

figure;imshow(uint8(I)),title('PCA compressed image');
imwrite(uint8(I),'PCA_compressed.png');


%host
alpha= input('The alpha Value = ');
%I=imread('Lena.png');
%figure;
%imshow(I);
%title('Original color image');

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
PSNR_in_image=10*log10(255^(2)/MSE_in_image);
SSIM=ssim(uint8(wimg),I);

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
max_NC;
