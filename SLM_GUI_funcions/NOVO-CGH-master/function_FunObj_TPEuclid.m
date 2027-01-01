function [loss, df ] = function_FunObj_TPEuclid( phase, source, z, Nx, Ny,  maskFun, fresnelKernelFun, useGPU, grad_mode)
% grad_mode (12-30 fix): 'exact' (default) = the loss's true gradient; 'original' = the package's own,
% kept for tests only (System.gradient): drops the derivative of the normalisation sum(I^2), not constant: a wrong direction
if nargin < 9 || isempty(grad_mode); grad_mode = 'exact'; end
if ~any(strcmp(grad_mode, {'exact', 'original'}))
    error('NOVO-CGH gradient must be ''exact'' or ''original'', got ''%s''', grad_mode);
end
% 
% This function is called by Matlab's fmincon library.
% Computes loss and gradient for TWO-PHOTON NOVOCGH with a Euclidean cost function, 
% By specifying directly the square of the intensity !
% accepts variable intensity^2 patterns.. 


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
    
    
    I = abs(imagez.^2);
    mass = sum(I(:).^2);
    I = I/sqrt(mass);
    if sum(mask(:))>0
    V = mask/sum(mask(:)); 
    else 
        V = mask;
    end
    diffh = (I.^2-V).^2;
    if strcmp(grad_mode, 'original')
        temph = Nx*Ny*sqrt(mass)*(4.*(I.^3)-4.*I.*V);   % the package's original (before 12-30)
    else
        r = I.^2 - V;
        temph = 8*I/sqrt(mass).*(r - sum(r(:).*I(:).^2));   % 2 dL/dI, with the normalisation's term
    end
    
    
    temph = imagez.*temph;
    temph = conj(HStack).*(Nx*Ny*ifft2(ifftshift(temph)));
        %Compute losses
    loss = loss + sum(sum(diffh )); 
        %Compute gradient
    df = df +  temph ;
end
dfphase = source.*(- real(df).*sin(phase) + imag(df) .* cos(phase));
df = gather(real(dfphase(:)));
loss = gather(real(loss));
end

