% =========================================================================
% Fichier : log_GA_Evolution_wrapper.m
%
% Rôle : Wrapper pour OutputFcn du GA.
%        L'anonymous function @(opts,state,flag)... dans le script principal
%        ne capturait pas les valeurs de retour [state, options, optchanged],
%        ce qui provoquait un comportement indéfini du solveur GA.
%        Ce wrapper nommé garantit que les trois sorties sont correctement
%        transmises au GA à chaque itération.
% =========================================================================
function [state, options, optchanged] = log_GA_Evolution_wrapper( ...
    options, state, flag, modelName, targetDataName, downsample_step)

    [state, options, optchanged] = log_GA_Evolution( ...
        options, state, flag, modelName, targetDataName, downsample_step);

end