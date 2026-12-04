
// TODO:: 
//        gamma delays are a little awkward, but chrysi enjoyed them. 
//        consider moving them to global, so she can enable the delays whenever she'd like regardless of cell
//          -- - - - Done. Added fallback to end of delay function that waits double the delay time and sends a note off ( see if that helps prevent hanging notes )
//                          expresssion pedals adjust delay time, assign two footpedals to turn the delays on and off ( each )                      
//
//        move the cells which process input to the bottom row of the controller and create a "dummy" scene which is for any cells that do not process input
//          -- - - - Done.
//
//        double checked epsilon 
//          -- - - - Done.
//
//        BIG ! change (potentially)
//        changed all handleInput() functions to take MidiMsg msg value instead of a reference MidiMsg @ msg
//          -- - - - Done.
//
//        lambda for some reason has it's own unique extensions but also produces theta's extensions
//          -- - -0- Not done. still struggling
//
//        need kill button


// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//
//  disklavier utilizes large note extensions where each note 
//  has assigned "stacks" which build upon it 
//
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 

@import "c-scenes.ck" // see the scenes

// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// identities
int controllerID; int disklavierInID; int disklavierOutID;
int keyboardID;

// flags
int usingDisk; int usingController;
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 



// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                args
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
if( !me.args() )
{ 
    cherr <= "input arguments required | [midi controller] ; [disklavier input] ; [disklavier output] / [hid keyboard id] (optional)" <= IO.nl(); 
    me.exit();
}
else if( me.args() == 3 )
{
    me.arg( 0 ) => Std.atoi => controllerID;
    me.arg( 1 ) => Std.atoi => disklavierInID;
    me.arg( 2 ) => Std.atoi => disklavierOutID;
    1 => usingController;
    1 => usingDisk;
}
if( me.args() == 4 )
    me.arg( 3 ) => Std.atoi => keyboardID;
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 



// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                  control
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// midi
MidiIn controller;
// disk in
MidiIn disklavierIn;
// disk
MidiOut disklavierOut;
// keyboard
Hid keyboard;
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 



// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                  scenes
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// global state class
GlobalStates states;
Gamma gamma( states );
Lambda lambda( states );
Theta theta( states );
Epsilon epsilon( states );
Dummy dummy( states );
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 



// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// open keyboard 
if( !keyboard.openKeyboard( keyboardID ) ) me.exit();
    cherr <= "keyboard '" <= keyboard.name() <= "' ready" <= "" <= IO.nl();

// open controller
if( usingController )
    if( !controller.open( controllerID ) ) 
        cherr <= "operating without MIDI controller." <= IO.nl();

// open disk input
if( usingDisk )
    if( !disklavierIn.open( disklavierInID ) ) 
        cherr <= "operating without MIDI output." <= IO.nl();

// open disk output
if( usingDisk )
    if( !disklavierOut.open( disklavierOutID ) ) 
        cherr <= "operating without MIDI output." <= IO.nl();
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 




// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                  data & control
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// exit ticket
Event exit;

// scene enum and program change messages for each
1 => int THETA; 90 => int THETA_MSG;
2 => int GAMMA; 91 => int GAMMA_MSG;
3 => int EPSILON; 92 => int EPSILON_MSG;
4 => int LAMBDA; 93 => int LAMBDA_MSG;
0 => int DUMMY; 94 => int DUMMY_MSG;

// pc messages for delay switches
96 => int DELAY_ONE_SWITCH;
97 => int DELAY_TWO_SWITCH;

// current scene
THETA => int activeScene; 

// delay lengths
80::ms => dur delayOne; 400::ms => dur delayTwo;
int switchOne; int switchTwo;

// trill count
int trillCount;
// if the trill ended
Event trillOver;
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 



// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                  shreds
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// keyboard
spork ~ keyboardShred( keyboard, exit );
// controller
if( controller.good() )
    spork ~ controllerShred( controller );
// disklavier in & out
if( disklavierIn.good() && disklavierOut.good() )
    spork ~ disklavierShred( disklavierIn, disklavierOut );
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 



// forever from here on out
exit => now;
// exit ticket
MidiTools.flush( disklavierOut );


// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
//                  function & shred definitions
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// transition scene
fun void transitionScene( int sceneTo ) // should be called using the enums
{
    // transition
    if( sceneTo != activeScene )
    {
        // flush all
        MidiTools.flush( disklavierOut );
        cleanupScene();
        // swap
        <<< "from: ", activeScene, " to: ", sceneTo >>>;
        sceneTo => activeScene;
        // message
        cherr <= "Transitioning scenes . . . ";
        if( sceneTo == GAMMA )
            cherr <= "gamma";
        else if( sceneTo == LAMBDA )
            cherr <= "lambda";
        else if( sceneTo == THETA )
            cherr <= "theta";
        else if( sceneTo == EPSILON )
            cherr <= "epsilon";
        else if( sceneTo == DUMMY )
            cherr <= "dummy";

        0 => switchOne;
        0 => switchTwo;

        cherr <= " activeScene: " <= activeScene <= " ";

        // go
        cherr <= IO.nl();
    }
}

fun void cleanupScene()
{
    if( activeScene == GAMMA )
        gamma.cleanup();
    else if( activeScene == LAMBDA )
        lambda.cleanup();
    else if( activeScene == THETA )
        theta.cleanup();
    else if( activeScene == EPSILON )
        epsilon.cleanup();
    else if( activeScene == DUMMY )
        dummy.cleanup();

    states.cleanup();
}

// decrypt keyboard and edit global variables
fun void keyboardShred( Hid @ k, Event @ goTime )
{
    HidMsg msg;

    // go!
    while( true )
    {
        // wait
        k => now;

        // recv
        while( k.recv( msg ) )
        {
            // laptop num pad is 
            // x = msg.key - 88
            if( msg.isButtonDown() ) 
            {
                if( msg.key == 41 )
                {
                    // exit
                    goTime.broadcast();
                }
            }
            else if( msg.isButtonUp() )
            {
                ;
            }
        }
    }
}

// controller
fun void controllerShred( MidiIn @ c )
{
    MidiMsg msg;

    // go!
    while( true )
    {
        // wait
        c => now;

        while( c.recv( msg ) )
        {
            if( msg.data1 == MidiCodes.PROGRAMCHANGE )
            {
                if( msg.data2 == GAMMA_MSG )
                    transitionScene( GAMMA );
                else if( msg.data2 == LAMBDA_MSG )
                    transitionScene( LAMBDA );
                else if( msg.data2 == THETA_MSG )
                    transitionScene( THETA );
                else if( msg.data2 == EPSILON_MSG )
                    transitionScene( EPSILON );
                else if( msg.data2 == DUMMY_MSG )
                    transitionScene( DUMMY );
                else if( msg.data2 == DELAY_ONE_SWITCH )
                    ( ++switchOne % 2 ) => switchOne;
                else if( msg.data2 == DELAY_TWO_SWITCH )
                    ( ++switchTwo % 2 ) => switchTwo;
                <<< "switch one: ", switchOne, " switch two:", switchTwo >>>;
            }
            else if( msg.data1 == MidiCodes.CC )
            {
                /*
                    if( msg.data2 == MidiCodes.EXPRESSION_ONE ) // volumes
                    {
                        Math.clampf( MidiTools.midi2float( msg.data3 ) * 5000.0, 80.0, 5000.0 )::ms => delayOne;
                        <<< "echo one length: ", delayOne, msg.data3 >>>;
                    }
                    else if( msg.data2 == MidiCodes.EXPRESSION_TWO )
                    {
                        Math.clampf( MidiTools.midi2float( msg.data3 ) * 5000.0, 80.0, 5000.0 )::ms => delayTwo;
                        <<< "echo two length: ", delayTwo, msg.data3 >>>;
                    }
                */
                ;
            }
        }
    }
}

// disk
fun void disklavierShred( MidiIn @ in, MidiOut @ out )
{
    MidiMsg msg;

    // go!
    while( true )
    {
        // wait
        in => now;

        // decrypt
        while( in.recv( msg ) )
        {
            // scene
            if( activeScene == THETA )
            {
                theta.handleInput( msg, out ); // boom
            }
            else if( activeScene == GAMMA )
            {
                gamma.handleInput( msg, out );
            }
            else if( activeScene == EPSILON )
            {
                epsilon.handleInput( msg, out );
            }
            else if( activeScene == LAMBDA )
            {
                lambda.handleInput( msg, out );
            }

            // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
            //          delays
            // - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
            if( switchOne )
            { // this formatting is nice
                spork ~ MidiTools.delayMidiMsg( msg, 
                                                delayOne, // delay length
                                                Math.random2( 1, 3 ) * 12, // randomized octave
                                                out ); // send it here
            }
            if( switchTwo )
            { // this formatting is nice
                spork ~ MidiTools.delayMidiMsg( msg, 
                                                delayTwo, // delay length
                                                Math.random2( 1, 3 ) * 12, // randomized octave
                                                out ); // send it here
            }
        }
    }
}

/*
    if( activeScene == 1 )
    {
        if( msg.data2 == 62 ) // D3
            spork ~ outStack( [ 73, 77, 82 ], [ 49, 31, 22 ], 150::ms, released[msg.data2], disklavierOut ); // c4, f4, Bb4
        else if( msg.data2 == 76 ) // E4
            spork ~ outStack( [ 60, 65, 70 ], [ 48, 27, 32 ], 200::ms, released[msg.data2], disklavierOut );
        else if( msg.data2 == 82 ) // Bb4
            spork ~ outStack( [ 82 + 12, 82 + 24, 82 + 36 ], [ 45, 52, 39 ], 10::ms, released[msg.data2], disklavierOut );
        else if( msg.data2 == 83 ) // B4
            spork ~ outStack( [ 83 - 12, 83 - 24, 82 - 36 ], [ 45, 52, 39 ], 50::ms, released[msg.data2], disklavierOut );
    }
    else if( activeScene == 2 )
    {
        if( msg.data2 == 67 )
        {
            spork ~ outPhrase( [ 74, 90 - 12, 81, 85 ], [ msg.data3, msg.data3 / 4 ], [ 500::ms ], released[msg.data2], disklavierOut );
        }
        else if( msg.data2 == 69 )
        {
            spork ~ outPhrase( [ Math.random2( 23, 69 ), Math.random2( 23, 69 ), Math.random2( 23, 69 ), Math.random2( 23, 69 ) ], [ msg.data3, msg.data3 / 4 ], [ 26::ms ], released[msg.data2], disklavierOut );
        }
        else if( msg.data2 == 79 || msg.data2 == 81 )
        {
            trillCount++;

            if( trillCount == 24 )
                spork ~ outPhrase( [ 74, 76 ], [ 32::ms ], trillOver, disklavierOut );
            else if( trillCount == 36 )
                spork ~ outPhrase( [ 69, 71 ], [ 64::ms ], trillOver, disklavierOut );
            else if( trillCount == 48 )
                spork ~ outPhrase( [ 67, 66 ], [ 128::ms ], trillOver, disklavierOut );
            else if( trillCount == 60 )
                spork ~ outPhrase( [ 57, 59 ], [ 256::ms ], trillOver, disklavierOut );
            else if( trillCount == 88 )
            {
                trillOver.broadcast();
                0 => trillCount;
            }
        }
    }
*/