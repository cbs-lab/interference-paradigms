% Flanker experiment with manipulation of SOA

% panis 13 nov 2025

% 40 blocks of 48 trials  = 1920 trials x 2s = 70 minutes

% 4 SOAs  (0,33,66,100) x   2 congruency

% target  presented until response!

% white on black !!

% deadline  600 ms

clear all;

try

% Clear the workspace
close all;
clear;
sca;

% Setup PTB with some default values
PsychDefaultSetup(2);

% Seed the random number generator
rng('shuffle')

% paths and vars
addpath('~/Documents/Experiments/exfunc/');      % path to the library with aux functions
expath = '~/Documents/Experiments/Flanker_task/';  % path to your program
%tid_xfile=[expath 'dataStroop_SOA_test.dat'];    % data file

%iv_list='word color '; 
%tv_list='pid gen age hand glasses ss bl tr practice rd fixationduration blankduration targetduration ';  
%dv_list='corresp resp respac resperr rt outlier';
%save_list=[tv_list iv_list dv_list];            

% trial inserts:
% systematic permutations of all combinations of independent variables
% if some combinations occur more often others or not at all, code it here
% can exceed the number of blocks per trial, but #inserts/#blocks must be
% an integral number!
% columns correspond to first entries in IV list: 

% column 1: target (1=left,2=right)
% column 2: flankers (1=left, 2=right)
% column 3: SOA (1= 0 ms,  2=  33 ms,  3 = 66 ms, 4 =100)

% 10 trial types (5soa x 2comp) with 4 trials per type = 40 trials per block 

t_inserts=[...
    1 1 1;
    1 2 1;
    2 1 1;
    2 2 1;
 
     1 1 2;
     1 2 2;
     2 1 2;
     2 2 2;
     
     1 1 3;
     1 2 3;
     2 1 3;
     2 2 3;
     
     1 1 4;
     1 2 4;
     2 1 4;
     2 2 4;
     
       
     1 1 1;
     1 2 1;
     2 1 1;
     2 2 1;

     1 1 2;
     1 2 2;
     2 1 2;
     2 2 2;

     1 1 3;
     1 2 3;
     2 1 3;
     2 2 3;

     1 1 4;
     1 2 4;
     2 1 4;
     2 2 4;

 
     1 1 1;
     1 2 1;
     2 1 1;
     2 2 1;

     1 1 2;
     1 2 2;
     2 1 2;
     2 2 2;

     1 1 3;
     1 2 3;
     2 1 3;
     2 2 3;

     1 1 4;
     1 2 4;
     2 1 4;
     2 2 4];
    
%% block inserts
b_inserts=[1;0;0;0;0;0;0;0;0;0;0;...   %10
             0;0;0;0;0;0;0;0;0;0;...   %20
             0;0;0;0;0;0;0;0;0;0;...   %30
             0;0;0;0;0;0;0;0;0;0];     %41 blocks of which 40 experimental

%tpb=trials_per_block
tpb = 48;%40  = 2 target x 2 location x 5 soa x 2 rep 

%choose so that there is a natural number of repetitions per session:
%#inserts/#blocks must be an integral number!
%rest is done by the program: it counts the number of trials inserts and block inserts, 
%then creates a sequence where every condition 
%occurs once in a string of consecutive blocks and there are enough such strings to fill out the sequence. 


% stimulus specifications

%durations are in frame units (check monitor specs)
fix_dur       = 30;  % 500

c0_dur = 36; % 600 ms


target_dur = 2;% 33
c1_dur = 2; % 33.33 ms
c2_dur = 2;
c3_dur = 30; % 500 ms -> 600 ms deadline

safety = 0.003; %this safety margin makes sure that the monitor can flip in time

%maxWait=.6; % .7 second

wordsize = 36;

escapeKey = KbName('ESCAPE');

% colors
screen_color = [128 128 128]; % black        
fix_color  = [0 0 0]; % grey         
txt_color = [0 0 0]; % grey

col_green = [0 128 0];
col_red = [128 0 0];

target_color = [0 0 0]; % grey

cue_color = [255 255 255]; % white


% define accessory stimulus
%rectColor = [1 1 1]; % color WHITE
%baseRect = [0 0 80 80]; % size
distance = 30; 
%sizepen = 4;
% 1 cm = 1 visuele graad op 57 cm afstand



% Here we set the size of the arms of our arrows
arrowDimPix = 10;

% Now we set the coordinates (these are all relative to zero we will let
% the drawing routine center the arrow at the correct location...)
rightxCoords = [0 -arrowDimPix 0 -arrowDimPix ];
rightyCoords = [0 arrowDimPix 0 -arrowDimPix ];
rightallCoords = [rightxCoords; rightyCoords];

leftxCoords = [0 arrowDimPix 0 arrowDimPix];
leftyCoords = [0 -arrowDimPix 0 arrowDimPix];
leftallCoords = [leftxCoords; leftyCoords];

% Set the line width for our arrow
lineWidthPix = 3;








var_declarations1;            


%% questions
pid      = input('Subject:          ');
ss       = input('Session:          ');
rd       = input('Randomisierung:   ');  % use sum of subject and session; 666='no permutation'
gen      = input('Gender:           ');  % 1=female   2=male (always alphabetically ordered)
age      = input('Age:              ');
hand     = input('Handedness:       '); % left=1   right=2
glasses  = input('Corrected vision? '); % no=1  yes=2

% screen_settings



% Set the screen number to the external secondary monitor if there is one
% connected
screenNumber = max(Screen('Screens'));

% Define black, white and grey
white = WhiteIndex(screenNumber);
grey = white / 2;
black = BlackIndex(screenNumber);

Screen('Preference','SkipSyncTests',2); 
Screen('Preference', 'Verbosity', 0);

% Open the screen
[window, windowRect] = PsychImaging('OpenWindow', screenNumber, black, [], 32, 2);
Screen('Preference','SkipSyncTests',2); 



% remove cursor (after OpenWindow)
HideCursor;

%disabling keyboard input to Matlab
ListenChar(2);

% Set maximum priority level
topPriorityLevel = MaxPriority(window);
Priority(topPriorityLevel);





% Query the frame duration
framedur = Screen('GetFlipInterval', window); % 0.0167 


% Get the centre coordinate of the window
[xCenter, yCenter] = RectCenter(windowRect);

% Set the blend funciton for the screen
Screen('BlendFunction', window, 'GL_SRC_ALPHA', 'GL_ONE_MINUS_SRC_ALPHA');

Screen('FillRect', window, screen_color);
Screen('TextColor', window, txt_color); 
Screen('TextSize', window, wordsize);
Screen('TextFont', window, 'Arial');
% Flip to clear
Screen('Flip', window);





% init
randomize_t_inserts;    %randomizes the trials

% set back a few counters for the next block
cum_rt_bl=0;        % correct RT
freq_error_bl=0;    %number of errors
freq_outliers_bl=0; %number of no responses    





% instruction screen
Screen('FillRect', window,screen_color);

DrawFormattedText(window, ['Hallo! \n\n Welcome to this flanker experiment. \n\n\n\n' ...
    'In each trial you will see a central arrow pointing left or right surrounded by 4 arrows. \n\n' ...
    'Your task is to respond as fast and accurate as possible to the direction of the central arrow, and ignore the others. \n\n' ...
    'Please respond to a left-pointing central arrow by pressing the left button with your left index finger; \n\n' ...
    'respond to a right-pointing central arrow by pressing the right button with your right index finger. \n\n' ...
    'Always keep your fingers on the buttons during a block of trials. \n\n' ...
    'There is a response deadline of 600 ms - try to avoid the "too slow" message. \n\n\n\n' ...
    'Press any button to start with a practice block, followed by 40 experimental blocks. \n\n' ...
    'You can take a short break between the blocks. Success!'],...
            'center', 'center', txt_color);

Screen('Flip',window); 
%KbWait([], 2);

KbStrokeWait;




Screen('Flip',window); 

% main sequence ------------------------------------------------------
for bl=1:(bps+pbps)
    
    % block-independent variables (all the IVs that are varied in blocks)

    practice = b_inserts(bl,1); % 1=practice
    %...

    % create data matrix to save data for each for each block
    respMat = NaN([tpb, 27]); % save 26 numbers for each trial per block 

    %RTBox('clear')
    
   % Screen('TextColor', window, [255 0 0]);
    if practice == 1
    text_block_message=['Block ' num2str(bl) ' of ' num2str(bps+pbps) '\n Practice block. \n\n' ...
        'Press a button to continue...'];
    else
    text_block_message=['Block ' num2str(bl) ' of ' num2str(bps+pbps) '\n\n' ...
        'Press a button to continue...'];
    end
    Screen('FillRect', window,screen_color);
    DrawFormattedText(window, text_block_message, 'center','center',txt_color);


    Screen('Flip',window); 



    % allow to QUIT when pressing ESC during screen with info block number
    %[secs, keyCode, deltaSecs] = KbStrokeWait;
    %if KeyCode(escapeKey)
    %           ShowCursor;
    %           ListenChar(0); 
    %           sca;
    %           return
    %end



    KbStrokeWait;

    Screen('Flip',window); % turn off block number

    % Create queue for millikeys
       % create a queue to collect button presses from LabHackers
        % Millikeys - device 12 or 15   - use 


        %keys=[11, 14];
        %keylist=zeros(1,256); %%create a list of 256 zeros
        %keylist(keys)=1; %%set keys you interested in to 1

      [id,name] = GetKeyboardIndices;

    deviceID = id(9);
    KbQueueCreate(deviceID);
    KbQueueStart(deviceID);

  

  %----------------------------------trial sequence --------------  
    for tr=1:tpb % trials per block
  
        %%init
        resp    =0; 
        respac  =0; 
        resperr =0; 
        rt      =0; 
        outlier =0;
        
        % trial-independent variables (all the IVs varied in trials, columns of the trial insert matrix)
        target    = condlist(tr+(bl-1)*tpb,1);
        flanker   = condlist(tr+(bl-1)*tpb,2);    
        corresp = condlist(tr+(bl-1)*tpb,1); 
        SOA     = condlist(tr+(bl-1)*tpb,3); 

     
        KbQueueFlush(deviceID);

        % run! run! run!        %this is the section with the delicate timing!
       
        % Principle for the following: Draw a picture named 'w', "flip" it to the screen, and note the time.
        % SYNTAX: actual onset time of picture w's = Screen('Flip', w, desired time)




        % fixation point only
        Screen('FillRect', window, screen_color);
        Screen('FillOval', window, fix_color, [xCenter-3, yCenter-3, xCenter+3, yCenter+3]);        
        fix_onset = Screen('Flip',window);


        %C0 screen : blank
        Screen('FillRect', window, screen_color);
        c0_onset = Screen('Flip',window, fix_onset+(fix_dur*framedur)-safety); % end fixation




        % target
        Screen('FillRect', window, screen_color);    

        a=10;
        b=10;
        xrand = (a+b)*rand(1,1) -a;
        yrand = (a+b)*rand(1,1) -a;

        % present target for all SOAs
        if target == 1 % left-pointing target
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+yrand], 2); 
        elseif target == 2 % RIGHT pointing target 
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+yrand], 2);
        end

        % present flankers for SOA 1 (0 ms)
        if SOA == 1

         

           if flanker == 1 % left-pointing flankers

           

            % Draw 4 ARROWs in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter+distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
               
         


           elseif flanker == 2 % RIGHT pointing flankers  



            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter-distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
           end
        end

         target_onset=Screen('Flip',window,c0_onset+(c0_dur*framedur)-safety);
         initTime = GetSecs; 




        % C1 screen: flankers present for SOA = 1 and 2 (0 and 33 ms)
        Screen('FillRect', window, screen_color);      

         % present target for all SOAs
        if target == 1 % left-pointing target
            % Draw 1 ARROW in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+yrand], 2); 
        elseif target == 2 % RIGHT pointing target 
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+yrand], 2);
        end


        if SOA == 1 | SOA == 2
           if flanker == 1 % left-pointing flankers

            % Draw 4 ARROWs in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter+distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
                  
           elseif flanker == 2 % RIGHT pointing flankers  
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter-distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
           end
        end
        c1_onset = Screen('Flip',window, target_onset+(target_dur*framedur)-safety); % end fixation

          % C2 screen
        Screen('FillRect', window, screen_color);
       
        % present target for all SOAs
        if target == 1 % left-pointing target
            % Draw 1 ARROW in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+yrand], 2); 
        elseif target == 2 % RIGHT pointing target 
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+yrand], 2);
        end

        % present flankers 
        if SOA == 1 | SOA == 2 | SOA == 3
           if flanker == 1 % left-pointing flankers

            % Draw 4 ARROWs in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter+distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
                  
           elseif flanker == 2 % RIGHT pointing flankers  
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter-distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
           end
        end
        c2_onset = Screen('Flip',window, c1_onset+(c1_dur*framedur)-safety);




        % C3 screen
        Screen('FillRect', window, screen_color);
       
        % present target for all SOAs
        if target == 1 % left-pointing target
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+yrand], 2); 
        elseif target == 2 % RIGHT pointing target 
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+yrand], 2);
        end
        % present flankers 
        if SOA == 1 | SOA == 2 | SOA == 3 | SOA == 4
           if flanker == 1 % left-pointing flankers

            % Draw 4 ARROWs in white, set it to the correct positions and
            % set good quality antialiasing
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter+distance-(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, leftallCoords,...
                lineWidthPix, black, [xCenter-(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
                  
           elseif flanker == 2 % RIGHT pointing flankers  
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter-distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+distance+(arrowDimPix/2)+xrand yCenter+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter-distance+yrand], 2);
            Screen('DrawLines', window, rightallCoords,...
                lineWidthPix, black, [xCenter+(arrowDimPix/2)+xrand yCenter+distance+yrand], 2);
           end
        end
        c3_onset = Screen('Flip',window, c2_onset+(c2_dur*framedur)-safety);
      
        % final blank
        Screen('FillRect', window, screen_color);     

        blank2_onset = Screen('Flip',window,c3_onset+(c3_dur*framedur)-safety );
       

% CHECK RESPONSES IN QUEUE
         [pressed, firstpress] = KbQueueCheck(deviceID);



         if pressed
             if firstpress(11) ~= 0 % left button
                 rt = firstpress(11) - target_onset; 
                 resp = 1;
             elseif firstpress(14) ~= 0 %right button
                 rt = firstpress(14) - target_onset;
                 resp = 2;
             end


              if resp==corresp %correct response = 1 for left, 2 for right
                 respac=1;
                 cum_rt_bl=cum_rt_bl+rt; 
                 if bl==1
                    flanker_corr_feedback;
                 else
                     flanker_empty_feedback;
                 end
                else
                 respac = 0;
                   freq_error_bl=freq_error_bl+1;  
                   if bl==1
                    flanker_error_feedback;
                   else
                       flanker_empty_feedback;
                   end
                end
                
         
         else % not pressed
             freq_error_bl=freq_error_bl+1;   
             rt = 10;
             resp = 0;
             respac = 10;
             flanker_speed_feedback;
        end



       % calculate stimulus durations
       fixationduration = c0_onset - fix_onset;
       c0duration   = target_onset - c0_onset;
       targetduration = c1_onset - target_onset;
       c1duration   = c2_onset - c1_onset;
       c2duration   = c3_onset - c2_onset;
       c3duration   = blank2_onset - c3_onset;
       soa33 = c1_onset - target_onset;
       soa66 = c2_onset - target_onset;
       soa100 = c3_onset - target_onset;
       deadline = blank2_onset - target_onset;
       trialdur = blank2_onset - fix_onset;


        % Record the trial data into data matrix

        row = tr; 
        respMat(row, 1) = pid;
        respMat(row, 2) = ss;
        respMat(row, 3) = rd;
        respMat(row, 4) = gen;
        respMat(row, 5) = age;
        respMat(row, 6) = hand;
        respMat(row, 7) = glasses;   
        respMat(row, 8) = practice;
        respMat(row, 9) = bl;
        respMat(row, 10) = tr;
        respMat(row, 11) = target;
        respMat(row, 12) = flanker;
        respMat(row, 13) = SOA;
        respMat(row, 14) = fixationduration;
        respMat(row, 15) = c0duration;
        respMat(row, 16) = targetduration;
        respMat(row, 17) = c1duration;
        respMat(row, 18) = c2duration;
        respMat(row, 19) = c3duration;
        respMat(row, 20) = soa33;
        respMat(row, 21) = soa66;
        respMat(row, 22) = soa100;
        respMat(row, 23) = deadline;
        respMat(row, 24) = trialdur;
        respMat(row, 25) = rt * 1000; % RT in ms
        respMat(row, 26) = resp;
        respMat(row, 27) = respac;



    end %trial loop

    feedback_setting=[1,1,1]; 
    %block feedback
    txt2=['Correct responses: ', num2str(100*(tpb-freq_error_bl-freq_outliers_bl)/tpb), ' %'];
    txt3=['Errors: ', num2str(freq_error_bl)];
    txt4=['Mean RT: ', num2str(round(1000*cum_rt_bl/(tpb-freq_error_bl-freq_outliers_bl))), ' ms'];
    Screen('TextColor', window, [255 0 0]);
    Screen('DrawText', window, 'Last block:',xCenter-100,yCenter-90);
    Screen('TextColor', window, txt_color);

    if feedback_setting(1,1)==1 
        Screen('DrawText', window, txt2,xCenter-100,yCenter-30); 
    end
    if feedback_setting(1,2)==1 
        Screen('DrawText', window, txt3,xCenter-100,yCenter+0); 
    end
    if feedback_setting(1,3)==1 
        Screen('DrawText', window, txt4,xCenter-100,yCenter+30); 
    end

    Screen('TextColor', window, [255 0 0]);
    Screen('DrawText', window, 'Press a button to continue...',xCenter-100,yCenter+90);
    Screen('TextColor', window, txt_color);
    Screen('Flip',window); 

    KbStrokeWait;
    Screen('Flip',window); 

    %set back a few counters for the next block
    cum_rt_bl=0; freq_error_bl=0; freq_outliers_bl=0; 


    % save data at end of each block
    filename = ['WP2_2_1e_flanker_task_subj' num2str(pid) '_session' num2str(ss) '_block' num2str(bl)];

    savefile = ['~/Documents/Experiments/Flanker_task/' filename '.mat'];

    save(savefile, 'respMat');


end %block loop

KbQueueStop(deviceID)

% script say_bye2
Screen('TextColor', window, [255 0 0]);
text_bye='You are ready! Thanks a lot for your participation!';
textsize_bye=Screen('TextBounds',window,text_bye);
Screen('DrawText', window, text_bye,xCenter-textsize_bye(3)/2,yCenter-textsize_bye(4)/2);
Screen('TextColor', window, [0 0 0]);
Screen('Flip',window); 
%KbWait([], 2);
KbStrokeWait;

Screen('Flip',window); % turn off 

% enable transmission of keypresses to matlab
ListenChar(0); 

ShowCursor;

% exit
fclose('all'); Screen('CloseAll'); clear all; %RTBox('close');

%the try..catch structure around the program nicely prevents that MATLAB hangs when the program crashes
catch 
    fclose('all'); Screen('CloseAll'); clear all; ListenChar(0); ShowCursor;
    crash_str='ESCAPE/CRASH'; crash_str
end