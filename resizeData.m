function dataOut = resizeData(data, inputSize)
    % data: {I, bboxes} hücre dizisi; inputSize: [H W C]
    I       = data{1};
    bboxes  = data{2};

    % 1) Görseli yeniden boyutlandır
    Iresized = imresize(I, inputSize(1:2));

    % 2) Karşılık gelen kutuları ölçekle
    oldSize    = size(I,[1 2]);
    scaleH     = inputSize(1)/oldSize(1);
    scaleW     = inputSize(2)/oldSize(2);
    bboxesResized = bboxes .* [scaleW scaleH scaleW scaleH];

    % 3) Çıktıyı döndür
    dataOut = {Iresized, bboxesResized};
end
