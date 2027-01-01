function [loss, df ] = function_FunObj_VarIEuclid( phase, source, z, Nx, Ny,  maskFun, fresnelKernelFun, useGPU, grad_mode)
% grad_mode (12-30 fix): 'exact' (default) = the loss's true gradient; 'original' = the package's own,
% kept for tests only (System.gradient): N mass^2/4 times the true one (the direction right: mass is constant)
if nargin < 9 || isempty(grad_mode); grad_mode = 'exact'; end
if ~any(strcmp(grad_mode, {'exact', 'original'}))
    error('NOVO-CGH gradient must be ''exact'' or ''original'', got ''%s''', grad_mode);
end
% 
% This function is called by Matlab's fmincon library.
% Computes loss and gradient for NOVOCGH with a Euclidean cost function, accepts variable intensity patterns.. 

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
    mass = sum(I(:));
    I = I/mass;
    if sum(mask(:))>0
    V = mask/sum(mask(:)); 
    else 
        V = mask;
    end
    diffh = (I-V).^2;
    if strcmp(grad_mode, 'original')
        temph = Nx*Ny*mass*(I-V);                 % the package's original (before 12-30)
    else
        temph = 4/mass*((I-V) - sum((I(:)-V(:)).*I(:)));   % 2 dL/dI, with the normalisation's term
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

