#include <sourcemod>
#include <sdktools>

#define PLUGIN_NAME        "Anti DT Fix"
#define PLUGIN_VERSION    "1.0.0"
public Plugin myinfo =
{
    name        = PLUGIN_NAME,
    author        = "Sid",
    version        = PLUGIN_VERSION,
    url            = "https://github.com/sid3131/anti-ax/issues"
}

// Register player spawn event hook and command listener
public void OnPluginStart(){
    HookEvent("player_spawn", Event_PlayerSpawned);
    AddCommandListener(OnSWTeam, "jointeam");
}

// Check if client has cl_lagcompensation/cl_predict set to 0
void Check(int client){
    // Skip players who are not on a team yet (spectators are team 1 and are checked)
    if(GetClientTeam(client) == 0)
        return;

    // CBasePlayer::m_bLagCompensation on Linux (csgo_legacy server.so; Windows server.dll is 0xCC0).
    // Set from the client's cl_lagcompensation convar (0 if cl_predict is 0); checked by CLagCompensationManager.
    if ( GetEntData( client, 0xCD8, 1 ) == 0 ) {
        KickClient(client, "Set cl_lagcompensation to 1");
    }
}

// Handle player spawn event
public Action Event_PlayerSpawned(Event event, const char[] name, bool dontBroadcast)
{    
    int client = GetClientOfUserId(GetEventInt(event, "userid"));
    Check(client);
    return Plugin_Continue; 
}

// Handle join team command
public Action OnSWTeam(int client, const char[] command, int args){
    Check(client);
    return Plugin_Continue; 
}
