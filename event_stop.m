%% 6.2  Hilfsfunktionen ---------------------------------------------------
function [value, isterminal, direction] = event_stop(~, s, xB, rB, hB)     % Teil meiner Eventfunktion: Wann ist Schluss? --> Ich muss 0-Events definieren (xB, rB, hB in Kurzform mitgegeben. Du definierst nicht separat, weil beim Aufruf der Funktion als Argument bereits definiert) 
                                                                           % Prüft auf: 1) Seiten‑Treffer des Zylinders  2) Bodenkontakt
    x = s(1); y = s(2); z = s(3);
    horizDist = hypot(x - xB, z);   % hier bereits die Hypotenuse berechnet (Vorbereitung für 3D)

    %  Wert ergibt nur dann eine Nullstelle, wenn Ball im y‑Bereich der Flasche ist – andernfalls bleibt er >0, damit ODE45 kein Event sucht
    if y >= 0 && y <= hB
        valueBottle = horizDist - rB;     
    else
        valueBottle =  rB;           % positive Konstante (kein Vorzeichenwechsel) ... kann eine beliebige positive Zahl sein
    end

    % Events definieren:               (müsste man alles bei eingebautem austitschen ändern)
    value      = [valueBottle; y];    % Baut den Event-Vektor auf; 1: Kontakt mit Flasche als Zylinder, 2: Bodenkontakt (heißt y = 0) 
    isterminal = [1; 1];              % Sagt dem Solver: Beim ersten Nullstellen-Treffer von Event 1 und 2 sofort stoppen (1 bis ... = terminal; 0 = Nicht-terminal: Der Solver meldet das Ereignis, integriert aber sofort weiter. So könnte man mehrere Ereignisse in einer Simulation aufzeichnen, ohne jedes Mal neu zu starten.)
    direction  = [-1; -1];            % verhindert Fehlalarme, falls der Ball bereits unter y = 0 startet (Simulation hört nur bei 0-Durchgang „von + nach –" auf)
end