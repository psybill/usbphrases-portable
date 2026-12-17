#import <AppKit/AppKit.h>
#include <fstream>
#include <iterator>
#include <stdexcept>
#include "patcher/macho.h"
static void fail(NSString *s) { throw std::runtime_error(s.UTF8String); }
static NSString *join(NSString *a, NSString *b) { return [a stringByAppendingPathComponent:b]; }
static int run(NSString *exe, NSArray<NSString *> *args) {
    NSTask *t=[NSTask new]; t.executableURL=[NSURL fileURLWithPath:exe]; t.arguments=args;
    NSError *e=nil; if (![t launchAndReturnError:&e]) fail(e.localizedDescription);
    [t waitUntilExit]; return t.terminationStatus;
}
static void cmd(NSString *exe, NSArray<NSString *> *args) { if(run(exe,args)) fail([NSString stringWithFormat:@"Failed: %@ %@",exe,[args componentsJoinedByString:@" "]]); }
static void alert(NSString *s) { NSAlert *a=[NSAlert new]; a.messageText=@"USB-Phrases"; a.informativeText=s; [a runModal]; }
int main() { @autoreleasepool {
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
    NSFileManager *fm=NSFileManager.defaultManager;
    NSString *home=NSHomeDirectory(), *work=nil, *out=nil;
    NSString *moddir=join(home,@"Library/Application Support/usbphrases-lite"), *modlog=join(home,@"Library/Logs/usbphrases-lite.log");
    NSString *cache=join(home,@"Library/Caches/usbphrases-lite");
    NSString *portable=[NSBundle.mainBundle.bundlePath stringByDeletingLastPathComponent];
    NSString *saved=join(portable,@"usbplayed.txt");
    bool started=false, keepdir=true, keeplog=true, safe=true, remember=false, played=true, configOwned=false;
    bool phrases=true;
    try {
        NSString *src=@"/Applications/rekordbox 7/rekordbox.app", *res=NSBundle.mainBundle.resourcePath;
        if (![fm fileExistsAtPath:join(src,@"Contents/MacOS/rekordbox")]) fail(@"Original rekordbox 7 not found.");
        if (run(@"/usr/bin/pgrep",@[@"-x",@"rekordbox"])==0) fail(@"Close rekordbox first.");
        NSString *parent=join(home,@"Applications"); NSError *e=nil;
        if ([NSBundle.mainBundle.bundlePath containsString:@"/AppTranslocation/"])
            fail(@"macOS is running USB-Phrases from an isolated location. Quit this launcher, then use Finder to move USB-Phrases.app to another folder and back beside config.txt. Open it again.");
        NSString *cfg=join(portable,@"config.txt");
        if (![fm fileExistsAtPath:cfg])
            fail(@"config.txt was not found. Keep it beside USB-Phrases.app.");
        if ([fm fileExistsAtPath:cfg]) {
            NSString *raw=[NSString stringWithContentsOfFile:cfg encoding:NSUTF8StringEncoding error:&e];
            if (!raw) fail(e.localizedDescription);
            for (NSString *line in [raw componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet]) {
                NSArray *parts=[line componentsSeparatedByString:@"="];
                if (parts.count!=2) continue;
                NSString *key=[parts[0] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
                NSString *value=[parts[1] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
                if (![value isEqual:@"0"] && ![value isEqual:@"1"]) continue;
                bool on=[value isEqual:@"1"];
                if ([key isEqual:@"usbphrases"]) phrases=on;
                if ([key isEqual:@"usbplayed"]) played=on;
                if ([key isEqual:@"usbplayed_keep"]) remember=on;
            }
        }
        for (NSString *path in @[moddir,modlog,cache])
            if ([fm fileExistsAtPath:path]) fail([NSString stringWithFormat:@"Existing portable data must be backed up before launch: %@",path]);
        if (![fm createDirectoryAtPath:parent withIntermediateDirectories:YES attributes:nil error:&e]) fail(e.localizedDescription);
        std::string pattern=join(parent,@"USB-Phrases-Run.XXXXXXXX").fileSystemRepresentation;
        if (!mkdtemp(pattern.data())) fail(@"Cannot create temporary folder.");
        work=[NSString stringWithUTF8String:pattern.c_str()]; out=join(work,@"USB-Phrases.app");
        cmd(@"/bin/cp",@[@"-c",@"-R",src,out]);
        NSString *bin=join(out,@"Contents/MacOS/rekordbox");
        std::ifstream in(bin.fileSystemRepresentation,std::ios::binary);
        if (!in) fail(@"Cannot read rekordbox executable.");
        std::vector<uint8_t> data((std::istreambuf_iterator<char>(in)),{}); in.close();
        auto r=macho::patch(data); if (!r.error.empty()) throw std::runtime_error(r.error);
        for (auto &a:r.archs) if (!a.patched) fail(@"No compatible hooks found.");
        std::ofstream f(bin.fileSystemRepresentation,std::ios::binary|std::ios::trunc); f.write(reinterpret_cast<const char*>(data.data()),data.size()); f.close(); if(!f) fail(@"Cannot write patched executable.");
        NSString *lib=join(out,@"Contents/MacOS/librbmods.dylib"), *ent=join(res,@"entitlements.plist"), *resources=join(out,@"Contents/Resources"), *plist=join(out,@"Contents/Info.plist");
        cmd(@"/bin/cp",@[join(res,@"librbmods.dylib"),lib]);
        cmd(@"/bin/mkdir",@[@"-p",join(resources,@"rbmods")]);
        cmd(@"/bin/cp",@[join(res,@"LICENSE"),join(res,@"NOTICE.md"),join(resources,@"rbmods")]);
        cmd(@"/usr/bin/codesign",@[@"--force",@"--sign",@"-",lib]);
        cmd(@"/usr/bin/codesign",@[@"--force",@"--sign",@"-",@"--options",@"runtime",@"--entitlements",ent,bin]);
        cmd(@"/bin/cp",@[join(res,@"platendoos.icns"),join(resources,@"platendoos.icns")]);
        NSMutableDictionary *p=[NSMutableDictionary dictionaryWithContentsOfFile:plist]; if(!p) fail(@"Cannot read Info.plist.");
        p[@"CFBundleIconFile"]=@"platendoos.icns"; [p removeObjectForKey:@"CFBundleIconName"]; if(![p writeToFile:plist atomically:YES]) fail(@"Cannot write Info.plist.");
        cmd(@"/usr/bin/codesign",@[@"--force",@"--sign",@"-",@"--options",@"runtime",@"--entitlements",ent,out]);
        cmd(@"/usr/bin/codesign",@[@"--verify",@"--deep",out]);
        keepdir=[fm fileExistsAtPath:moddir]; keeplog=[fm fileExistsAtPath:modlog];
        if (![fm createDirectoryAtPath:moddir withIntermediateDirectories:YES attributes:nil error:&e]) fail(e.localizedDescription);
        configOwned=true;
        NSString *settings=[NSString stringWithFormat:@"usbphrases=%d\nusbplayed=%d\nusbplayed_keep=%d\n",phrases,played,remember];
        if (![settings writeToFile:join(moddir,@"config.txt") atomically:YES encoding:NSUTF8StringEncoding error:&e]) fail(e.localizedDescription);
        if (remember && played && [fm fileExistsAtPath:saved])
            if (![fm copyItemAtPath:saved toPath:join(moddir,@"usbplayed.txt") error:&e]) fail(e.localizedDescription);
        started=true; safe=false;
        int status=run(@"/usr/bin/open",@[@"-W",out]);
        safe=run(@"/usr/bin/pgrep",@[@"-f",join(out,@"Contents/")])==1;
        if(status) fail(@"rekordbox could not be opened.");
        if(!safe) fail(@"Processes still running; temporary files retained.");
    } catch(const std::exception &e) { alert([NSString stringWithUTF8String:e.what()]); }
    if(work && safe) {
        NSError *e=nil; if(![fm removeItemAtPath:work error:&e]) alert(e.localizedDescription);
        if (started && remember && played) {
            NSString *session=join(moddir,@"usbplayed.txt");
            if ([fm fileExistsAtPath:session]) {
                NSData *data=[NSData dataWithContentsOfFile:session options:0 error:&e];
                if (!data || ![data writeToFile:saved options:NSDataWritingAtomic error:&e]) {
                    alert(@"Could not save played marks; session data retained.");
                    return 1;
                }
            }
        }
        if(configOwned) for(NSString *p in @[moddir,modlog,cache]) {
            if(![fm fileExistsAtPath:p]) continue;
            if(![fm removeItemAtPath:p error:&e]) alert(e.localizedDescription);
        }
    }
    return 0;
} }
