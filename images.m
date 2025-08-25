% Görüntülerin bulunduğu klasörün yolunu belirtin
imageFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel'; 
if ~isfolder(imageFolder)
    error('Görüntü klasörü bulunamadı: %s', imageFolder);
end
% imageDatastore ile tüm görüntüleri yükle (jpg, png vb. dahil)
imds = imageDatastore(imageFolder, 'FileExtensions',{'.jpg','.png'});
numImages = numel(imds.Files); % Toplam görüntü sayısı
