%Image Watermarking using DWT-SVD
clc
close all
alpha=0.75; %embedding strength
I= imread('Lena.png');
I=I(:,:,1);
figure(1); imshow(I); title('Main image');
[LL1,HL1,LH1,HH1]= dwt2(I,'haar');
[LL2,HL2,LH2,HH2]= dwt2(LL1,'haar');
p= size(LL2);
%applying SVD on LL2
[Uy,Sy,Vy]=svd(LL2);
q=size(Sy);
%define watermark
I_w=imread('Peugeot_logo.png');
I_w=I_w(:,:,1);
I1_w= imresize(I_w,p);
figure(2); imshow(I1_w); title('Main watermark');
%applying SVD on watermark
[Uw,Sw,Vw]=svd(double(I1_w));
%embed watermark
Smark=Sy+alpha*Sw;
%Rebuild the sub-bands using SVD
LL2_1=Uy*Smark*Vy';
%Apply inverse dwt to get watermarked image
LL1_1=idwt2(LL2_1,HL2,LH2,HH2,'haar');
I_1=idwt2(LL1_1,HL1,LH1,HH1,'haar');
figure(3);imshow(uint8(I_1));title('Watermarked image');
[R,C]=size(I);
MXN=R*C;
MSE_in_image=sum(sum(((I)-(uint8(I_1))).^2))/MXN
PSNR_in_image=10*log10(255^(2)/MSE_in_image)
SSIM=ssim(uint8(I_1),I)
%stem(alpha,SSIM)
%hold on
%error_in_image= immse(uint8(I_1),I)
%extraction
[LL1_wmv,HL1_wmv,LH1_wmv,HH1_wmv]=dwt2(I_1,'haar');
[LL2_wmv,HL2_wmv,LH2_wmv,HH2_wmv]=dwt2(LL1_wmv,'haar');
[Uy_wmv,Sy_wmv,Vy_wmv]=svd(LL2_wmv);
Swrec=(Sy_wmv-Sy)/alpha;
WM=Uw*Swrec*Vw';
figure(4); imshow(uint8(WM));title('Extracted Watermark');
[R,C]=size(I1_w);
MXN=R*C;
MSE_in_watermark=sum(sum(((I1_w)-(uint8(WM))).^2))/MXN
PSNR_in_watermark=10*log10(255^(2)/MSE_in_watermark)
NC=normxcorr2(uint8(WM),I1_w);
[max_NC, imax]= max(abs(NC(:)));
max_NC
%stem(alpha,max_NC)
%error_in_watermark= immse(uint8(WM),I1_w)