%% 6.1  Hilfsfunktionen ---------------------------------------------------

function ds = dynamics(~, s, g, kDrag)   % Brauche ich für f ("~" bezieht sich auf Funktionseingang welcher nicht benötigt wird... ist ein Platzhalter für t)

    % Zustände aufteilen
    vx = s(4); 
    vy = s(5); 
    vz = s(6);
    v  = [vx; vy; vz]; % Geschwindigkeitsvektor
    vNorm = norm(v);   % Betrag (|v|)

    % Luftwiderstand (quadratisches Gesetz)
    if vNorm == 0
        aDrag = [0; 0; 0];
    else
        aDrag = -kDrag * vNorm * v; % Spaltenvektor Luftwiderstand (VZ wird hier festgelegt)
    end

    % Ableitung des Zustands
    ds = [ vx;                       % dx/dt
           vy;                       % dy/dt
           vz;                       % dz/dt 
           aDrag(1);                 % dvx/dt
           aDrag(2) - g;             % dvy/dt
           aDrag(3) ];               % dvz/dt 
end