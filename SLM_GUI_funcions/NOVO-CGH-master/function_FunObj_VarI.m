function [loss, df ] = function_FunObj_VarI( phase, source, z, Nx, Ny, thresholdh, thresholdl, maskFun, fresnelKernelFun, useGPU, grad_mode)
% grad_mode (12-30 fix): 'exact' (default) = the loss's true gradient; 'original' = the package's own,
% kept for tests only (System.gradient): 1/4 of the true one, without the 1/I_targ per target pixel
if nargin < 11 || isempty(grad_mode); grad_mode = 'exact'; end
if ~any(strcmp(grad_mode, {'exact', 'original'}))
    error('NOVO-CGH gradient must be ''exact'' or ''original'', got ''%s''', grad_mode);
end
% 
% This function is called by Matlab's fmincon library.
% Computes loss and gradient for NOVOCGH with a threshold-based cost function, with variable intensity patterns, and enforces darkness wherever specified ! 

if useGPU
df = zeros(Nx, Ny, 'gpuArray');
phase = gpuArray(phase);
source = gpuArray(source);
else
df = zeros(Nx, Ny);
end

loss = 0; 
phase = reshape(phase, [Nx, Ny]);
objectField = source.*exp(1i * phase);

for i = 1 : numel(z)
    HStack = fresnelKernelFun(i,i);
    mask = maskFun(i,i);  
   
    imagez = fftshift(fft2(objectField .* HStack));
    intenmask = mask;
    intenmask(intenmask==0) = 1; 
    %imageInten = abs(imagez.^2)./intenmask;
   imageInten = (abs(imagez.^2)./intenmask).*(mask >0); 
    maskh = (mask>0) .* (imageInten < thresholdh);
    diffh = maskh .* (imageInten - thresholdh);
    if strcmp(grad_mode, 'original')
        temph = imagez.*diffh;                    % the package's original (before 12-30)
    else
        temph = imagez.*(4*diffh./intenmask);   % 2 dL/dI: d(diffh^2)/dI = 2 diffh / I_targ
    end
    temph = conj(HStack).*(Nx*Ny*ifft2(ifftshift(temph)));
        %Compute losses
    loss = loss + sum(sum(diffh.^2 )); 
        %Compute gradient
    df = df +  temph;
end
dfphase = source.*(- real(df).*sin(phase) + imag(df) .* cos(phase));
df = gather(real(dfphase(:)));
loss = gather(real(loss));
end

