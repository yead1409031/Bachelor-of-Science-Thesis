clc
clear all
close all

gpo=rgb2gray(imread('Lena.png')); %load image into MATLAB
figure, imshow(gpo), title('original image');
%get image dimensions
[r,c]= size(gpo);
gpo3=double(gpo); %convert to double precision
%display image
axis off, axis equal
[m n]=size(gpo3);
mn=mean(gpo3,2); %compute row mean
%
%
%
%
X=gpo3-repmat(mn,1,n); %subtract row mean to obtain X

Z=1/sqrt(n-1)*X'; %create matrix, Z
covZ=Z' *Z; %covariance matrix of Z

%%SVD
%
%
%
[U,S,V]=svd(covZ);
variances=diag(S).*diag(S); %compute variances
%screen plot of variances
figure,bar(variances(1:30)),title('screen plot of variances')
%%Plot variances and cdf
VariancesCdf =0;
SumVariances = sum(variances);
str1= sprintf(' i           VariancesCdf           variances(i)          VariancesCdf/SumVariances');
disp(str1);
for i= 1:512
    VariancesCdf=VariancesCdf+variances(i);
    str2=sprintf('%f    %f    %f    %f',i, VariancesCdf, variances(i),VariancesCdf/SumVariances);
    disp(str2);
end

%%Extract first 40 principal components

PrinComps=40;
VV=V(:,1:PrinComps);
Y=VV'*X; %project data onto PCs
ratio=256/(2*PrinComps+1); %compression ration
XX=VV*Y; %convert back to original basis
XX=uint8(XX+repmat(mn,1,n)); %add the row means back on
figure, imshow(XX), axis off, title('reconstructed image')
