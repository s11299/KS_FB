clear; clc;

%% 1  Parameter -----------------------------------------------------------

g        = 9.81;            % Erdbeschleunigung [m/s²]
v0       = 10;              % Abwurfgeschwindigkeit [m/s]
alpha0    = 35;             % Abwurfwinkel [°]
phi0      = 10;             % Azimutwinkel [°] (notwendig bei 3D-Modell)

% Flasche
xBottle  = 8;               % x‑Position [m]
rBottle  = 0.07;            % Radius [m]
hBottle  = 0.5;               % Höhe [m] 

% Ball - DATEN
mBall  = 0.3;               % Masse [kg]
rBall  = 0.05;              % Radius [m] 
Cw     = 0.45;              % Widerstandskoeffizient (Kugel)
rhoAir = 1.225;             % Luftdichte [kg/m³]
A      = pi*rBall^2;        % Stirnfläche [m²]

kDrag  = 0.5 * rhoAir * Cw * A / mBall;  %  Faktor in a_drag = −k|v|v

%% 2  Anfangszustand ------------------------------------------------------
% Zustandsvektor: [x  y  z  vx  vy  vz]

state0 = [0, ...                            % x₀
          1, ...                            % y₀ (Abwurfhöhe)
          0, ...                            % z₀ 
          v0*cosd(alpha0)*cosd(phi0), ...              % vx₀
          v0*sind(alpha0), ...              % vy₀
          v0*cosd(alpha0)*sind(phi0)];                              % vz₀ 

%% 3  ODE‑Simulation ------------------------------------------------------
%  rechte Seite inkl. Luftwiderstand

f = @(t,s) dynamics(t,s,g,kDrag);

%  Stop‑Events: Treffer Zylinder ODER Boden

maxStep = 1e-2; %  kleine Schrittweite für zuverlässige Events (ich zwinge Matlab zu kleineren Schrittweite, da sonst Events unsichtbar bleiben könnten)  
                %  --> extrem wichtig, da ode45 Solver Schrittweite sonst selbst wählt 
t_span = [0, 10];  % Simulationszeit

opts = odeset("Events", @(t,s) event_stop(t,s,xBottle,rBottle,hBottle), ...  % Das ist meine Eventfunktion, ODESET Liefert eine Struktur, in der MATLAB alle Einstellungen sammelt, die der Solver ODE45 verwendet: Events ist ein Schlüsselwort. Steht dort eine Funktionsreferenz, ruft der Solver sie bei jedem Integrationsschritt auf, um Ereignisse (Nullstellen) zu detektieren und damit die Simulation zu beenden.
             "RelTol",1e-8, "AbsTol",1e-10, "MaxStep", maxStep);             % "RelTol,AbsTol,Maxstep" gibt Fehlertoleranz und Schrittweite an, mit CHAT gemacht

[t, S, tEvent, SEvent, iEvent] = ode45(f, t_span, state0, opts);             % Der SOLVER

%% 4.1  Ergebnisplot (2D‑Projektion) --------------------------------------- 

%figure('Name','Flunky Ball');
%plot(S(:,1), S(:,2), 'b', 'LineWidth', 1.5); hold on;

% Flasche als Rechteck 
%rectangle('Position',[xBottle-rBottle,0,2*rBottle,hBottle], ...
%          'EdgeColor','r','LineWidth',1.5);

%xlabel('x [m]'); ylabel('y [m]');
%title('Flunky‑Ball Wurfparabell');
%grid on; axis equal;
%xlim([0, max(S(:,1))*1.05]); ylim([0, max(S(:,2))*1.05]);

%% 4.2  Ergebnisplot (3D‑Projektion)----------------------------------------


figure('Name','Flunky Ball 3D');
%%z,x on ground, y is hight, 
plot3(S(:,1) ,S(:,3), S(:,2), ...
    'Color','#7E2F8E', 'LineWidth', 1); 
hold on;

xlabel('x [m]'); 
ylabel('z [m]');
zlabel('y [m]');

title('Trajetorie in 3D');
grid on; 
axis equal;
view(-35, 30);  %Set View angle and elevation

%Adding a Floor
x_range = linspace(0, xBottle*2);
z_range = linspace(min(S(:,3))-1, max(S(:,3))+1);
[X, Z] = meshgrid(x_range, z_range);

Y = zeros(size(X));  % y = 0 → Bodenhöhe

%Transparenter Boden, Surf is used to create a 3d surface, with a mesh (see
%can)
surf(X, Z, Y, 'FaceColor', [0.9290 0.6940 0.1250], ...
                'EdgeColor','none', ...
                    'FaceAlpha', 0.5); 

%===========================
% Flasche
%===========================

% Create cylinder coordinates
%Add 30 Points around the can, 10 points for height
[theta, z_cyl] = meshgrid(linspace(0, 2*pi, 30), linspace(0, hBottle, 2)); 

x_cyl = rBottle * cos(theta) + xBottle;
y_cyl = z_cyl;  % height (vertical axis)
z_cyl = rBottle * sin(theta);  % sideways direction (z-axis)

% Plot the can
surf(x_cyl, z_cyl, y_cyl, ...
    'FaceColor', [1.0, 0.84, 0.0], ...   % brownish color
    'EdgeColor', 'b', ...
    'FaceAlpha', 1);

%% 5  Textausgabe ---------------------------------------------------------

if isempty(iEvent)                                         % kein Event meiner Eventfunktion ist eingetroffen
    disp("Der Ball hat die Flasche nicht getroffen und den Boden nicht erreicht (Zeitrahmen < 10 s).");
else
    eventNames = ["Flasche getroffen", "Boden berührt"];   % Events der Eventfunktion (value(1) = Flasche, value(2) = Boden)
    fprintf('>> %s bei t = %.2f s, x = %.2f m, y = %.2f m, z = %.2f m\n', ...     % x,y,z sind in der TERMINALfunktion(eventstop) der Eventfunktion definiert
            eventNames(iEvent), tEvent, SEvent(1), SEvent(2), SEvent(3));
end


