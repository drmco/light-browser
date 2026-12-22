import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'light_cloud.dart';
import 'account.dart';

Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); await initializeLightCloud(); runApp(const LightApp()); }
class P{
 int accent=0xFFEDEDED,background=0xFF000000,surface=0xFF000000,glassColor=0xFFB7D8FF;
 double glassOpacity=0.18,glassBlur=18,widgetScale=1.1,musicBarSize=64;
 bool widgetsEnabled=true,showWatermark=false,musicBarEnabled=true;
 String nowPlaying='';
 String wallpaper='Mono',custom='',video='',font='Roboto';bool live=false,desktop=false,glass=true;
 List<Map<String,String>> scripts=[];
 List<Map<String,String>> bookmarks=[],history=[],downloads=[];
 List<String> widgets=['Clock','Search','Bookmarks','History','Downloads','Extensions','Notes','Music','Themes','Account','Settings'];
 List<Map<String,String>> customWidgets=[];List<String> extensions=[];
 P();
 P.load(SharedPreferences s){accent=s.getInt('a')??accent;if(accent==0xFFFFAD1F)accent=0xFFEDEDED;background=s.getInt('b')??background;surface=s.getInt('s')??surface;if(surface==0xFF090909)surface=0xFF000000;glassColor=s.getInt('glassColor')??glassColor;glassOpacity=s.getDouble('glassOpacity')??glassOpacity;glassBlur=s.getDouble('glassBlur')??glassBlur;widgetScale=s.getDouble('widgetScale')??widgetScale;musicBarSize=s.getDouble('musicBarSize')??musicBarSize;widgetsEnabled=s.getBool('widgetsEnabled')??true;showWatermark=s.getBool('showWatermark')??false;musicBarEnabled=s.getBool('musicBarEnabled')??true;nowPlaying=s.getString('nowPlaying')??'';glass=s.getBool('glass')??glass;wallpaper=s.getString('w')??wallpaper;custom=s.getString('cw')??'';video=s.getString('video')??'';font=s.getString('f')??font;live=s.getBool('live')??false;desktop=s.getBool('desktop')??false;widgets=s.getStringList('widgets')??widgets;customWidgets=(jsonDecode(s.getString('customWidgets')??'[]') as List).map((e)=>Map<String,String>.from(e)).toList();extensions=s.getStringList('extensions')??[];scripts=(jsonDecode(s.getString('scripts')??'[]') as List).map((e)=>Map<String,String>.from(e)).toList();bookmarks=(jsonDecode(s.getString('bookmarks')??'[]') as List).map((e)=>Map<String,String>.from(e)).toList();history=(jsonDecode(s.getString('history')??'[]') as List).map((e)=>Map<String,String>.from(e)).toList();downloads=(jsonDecode(s.getString('downloads')??'[]') as List).map((e)=>Map<String,String>.from(e)).toList();}
 P copy(){final n=P();n.accent=accent;n.background=background;n.surface=surface;n.glassColor=glassColor;n.glassOpacity=glassOpacity;n.glassBlur=glassBlur;n.widgetScale=widgetScale;n.musicBarSize=musicBarSize;n.widgetsEnabled=widgetsEnabled;n.showWatermark=showWatermark;n.musicBarEnabled=musicBarEnabled;n.nowPlaying=nowPlaying;n.glass=glass;n.wallpaper=wallpaper;n.custom=custom;n.video=video;n.font=font;n.live=live;n.desktop=desktop;n.widgets=[...widgets];n.customWidgets=customWidgets.map((e)=>Map<String,String>.from(e)).toList();n.extensions=[...extensions];n.scripts=scripts.map((e)=>Map<String,String>.from(e)).toList();n.bookmarks=bookmarks.map((e)=>Map<String,String>.from(e)).toList();n.history=history.map((e)=>Map<String,String>.from(e)).toList();n.downloads=downloads.map((e)=>Map<String,String>.from(e)).toList();return n;}
 Future<void> save()async{final s=await SharedPreferences.getInstance();await s.setInt('a',accent);await s.setInt('b',background);await s.setInt('s',surface);await s.setInt('glassColor',glassColor);await s.setDouble('glassOpacity',glassOpacity);await s.setDouble('glassBlur',glassBlur);await s.setDouble('widgetScale',widgetScale);await s.setDouble('musicBarSize',musicBarSize);await s.setBool('widgetsEnabled',widgetsEnabled);await s.setBool('showWatermark',showWatermark);await s.setBool('musicBarEnabled',musicBarEnabled);await s.setString('nowPlaying',nowPlaying);await s.setBool('glass',glass);await s.setString('w',wallpaper);await s.setString('cw',custom);await s.setString('video',video);await s.setString('f',font);await s.setBool('live',live);await s.setBool('desktop',desktop);await s.setStringList('widgets',widgets);await s.setString('customWidgets',jsonEncode(customWidgets));await s.setStringList('extensions',extensions);await s.setString('scripts',jsonEncode(scripts));await s.setString('bookmarks',jsonEncode(bookmarks));await s.setString('history',jsonEncode(history));await s.setString('downloads',jsonEncode(downloads));}
}
class LightApp extends StatefulWidget{const LightApp({super.key});@override State<LightApp> createState()=>_AppState();}
class _AppState extends State<LightApp>{P p=P();@override void initState(){super.initState();SharedPreferences.getInstance().then((s){if(mounted)setState(()=>p=P.load(s));});}Future<void> save(P n)async{await n.save();if(mounted)setState(()=>p=n);}@override Widget build(BuildContext c)=>MaterialApp(title:'LIGHT',debugShowCheckedModeBanner:false,theme:ThemeData(brightness:Brightness.dark,useMaterial3:true,fontFamily:p.font,scaffoldBackgroundColor:Color(p.background),canvasColor:Color(p.background),cardColor:Color(p.surface),appBarTheme:const AppBarTheme(backgroundColor:Color(0xFF000000),surfaceTintColor:Colors.transparent,elevation:0),colorScheme:ColorScheme.fromSeed(seedColor:Color(p.accent),brightness:Brightness.dark).copyWith(surface:Color(p.surface))),home:Browser(p:p,onSave:save));}
class Browser extends StatefulWidget{const Browser({super.key,required this.p,required this.onSave});final P p;final Future<void> Function(P) onSave;@override State<Browser> createState()=>_BrowserState();}
class _LightTab { _LightTab({required this.id,this.url}) : title = 'New tab'; final int id; String? url; String title; String group='Ungrouped'; }
class _BrowserState extends State<Browser>{final address=TextEditingController();InAppWebViewController? web;String? url,notice;bool busy=false,musicOpen=false,musicMounted=false;final List<_LightTab> tabs=[];final List<String> tabGroups=['Ungrouped'];int activeTab=-1,nextTabId=1;void push(Widget w)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>w));
void _setActiveUrl(String target){if(activeTab<0){tabs.add(_LightTab(id:nextTabId++,url:target));activeTab=tabs.length-1;}else{tabs[activeTab].url=target;}url=target;}
void newTab(){setState((){tabs.add(_LightTab(id:nextTabId++));activeTab=tabs.length-1;url=null;web=null;busy=false;notice=null;address.clear();});}
void switchTab(int index){if(index<0||index>=tabs.length||index==activeTab)return;setState((){activeTab=index;url=tabs[index].url;web=null;busy=false;notice=null;address.text=url??'';});}
void closeTab(int index){if(index<0||index>=tabs.length)return;setState((){tabs.removeAt(index);if(tabs.isEmpty){activeTab=-1;url=null;}else{if(index<activeTab)activeTab--;else if(index==activeTab)activeTab=math.min(index,tabs.length-1).toInt();url=tabs[activeTab].url;}web=null;busy=false;address.text=url??'';});}
Future<void> go()async{
 final x=address.text.trim();
 if(x.isEmpty)return;
 final parsed=Uri.tryParse(x);
 if(parsed==null){setState(()=>notice='That address is not valid.');return;}
 final looksLikeAddress=x.contains('.')&&!x.contains(' ');
 if(!parsed.hasScheme&&!looksLikeAddress){final target='https://www.google.com/search?q=${Uri.encodeQueryComponent(x)}';setState((){_setActiveUrl(target);notice='Search powered by Google for now. LIGHT Search is not connected yet.';busy=true;});await web?.loadUrl(urlRequest:URLRequest(url:WebUri(target)));return;}
 final target=parsed.hasScheme?parsed.toString():'https://$x';
 final uri=Uri.tryParse(target);
 if(uri==null||!['http','https'].contains(uri.scheme)||uri.host.isEmpty){
   setState(()=>notice='Only valid HTTP and HTTPS website addresses are supported.');
   return;
 }
 setState(() { _setActiveUrl(target); notice=null; busy=true; });
 await web?.loadUrl(urlRequest:URLRequest(url:WebUri(target)));
}
Future<String> uploadSync() async {
 final user=lightSupabase.auth.currentUser;
 if(user==null)return 'Sign in to your LIGHT account first.';
 final p=widget.p;
 final data=<String,dynamic>{
  'version':1,
  'accent':p.accent,'background':p.background,'surface':p.surface,
  'wallpaper':p.wallpaper,'font':p.font,'live':p.live,'desktop':p.desktop,'glass':p.glass,'glassColor':p.glassColor,'glassOpacity':p.glassOpacity,'glassBlur':p.glassBlur,
  'widgets':p.widgets,'customWidgets':p.customWidgets,'bookmarks':p.bookmarks,
 };
 await lightSupabase.from('light_browser_sync').upsert({
  'user_id':user.id,'data':data,'updated_at':DateTime.now().toUtc().toIso8601String(),
 },onConflict:'user_id');
 return 'Backup completed. Bookmarks and appearance are stored in your account.';
}
Future<String> restoreSync() async {
 final user=lightSupabase.auth.currentUser;
 if(user==null)return 'Sign in to your LIGHT account first.';
 final row=await lightSupabase.from('light_browser_sync').select('data').eq('user_id',user.id).maybeSingle();
 if(row==null)return 'No LIGHT cloud backup exists for this account yet.';
 final raw=row['data'];
 if(raw is! Map)return 'The cloud backup has an invalid format.';
 final data=Map<String,dynamic>.from(raw);
 final n=widget.p.copy();
 int? color(String key)=>data[key] is num?(data[key] as num).toInt():null;
 n.accent=color('accent')??n.accent;
 n.background=color('background')??n.background;
 n.surface=color('surface')??n.surface;
 const wallpapers=['Aurora','Dusk','Deep ocean','Mono','Dream','Nebula','Glass tide','Solar','Nocturne','Afterglow'];
 const fonts=['Roboto','serif','monospace'];
 if(wallpapers.contains(data['wallpaper']))n.wallpaper=data['wallpaper'] as String;
 if(fonts.contains(data['font']))n.font=data['font'] as String;
 n.live=data['live']==true;
 n.desktop=data['desktop']==true;
 n.glass=data['glass']!=false;
 n.glassColor=color('glassColor')??n.glassColor;
 if(data['glassOpacity'] is num)n.glassOpacity=(data['glassOpacity'] as num).toDouble().clamp(0.04,0.55).toDouble();
 if(data['glassBlur'] is num)n.glassBlur=(data['glassBlur'] as num).toDouble().clamp(0,32).toDouble();
 const allowedWidgets=['Clock','Search','Bookmarks','History','Downloads','Extensions','Notes','Themes','Account','Settings','Weather'];
 if(data['widgets'] is List)n.widgets=(data['widgets'] as List).whereType<String>().where(allowedWidgets.contains).toSet().toList();
 if(data['customWidgets'] is List){
  n.customWidgets=(data['customWidgets'] as List).whereType<Map>().map((e)=>Map<String,String>.fromEntries(e.entries.map((v)=>MapEntry(v.key.toString(),v.value.toString())))).where((e)=>['Link','Note'].contains(e['type'])&&(e['title']??'').isNotEmpty&&(e['value']??'').isNotEmpty).take(20).toList();
 }
 if(data['bookmarks'] is List){
  n.bookmarks=(data['bookmarks'] as List).whereType<Map>().map((e)=>Map<String,String>.fromEntries(e.entries.map((v)=>MapEntry(v.key.toString(),v.value.toString())))).where((e){final u=Uri.tryParse(e['url']??'');return u!=null&&['http','https'].contains(u.scheme)&&u.host.isNotEmpty;}).take(500).toList();
 }
 await widget.onSave(n);
 return 'Cloud backup restored. Your local history and downloads were left untouched.';
}
Future<void> clearBrowserData()async{
 await web?.clearCache();
 await web?.clearHistory();
 await CookieManager.instance().deleteAllCookies();
 final n=widget.p.copy();
 n.history.clear();
 await widget.onSave(n);
 if(mounted){
   setState(()=>url=null);
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('History, cache and cookies cleared. Bookmarks were kept.')));
 }
}
Future<void> recordVisit(WebUri? raw) async {final value=raw?.toString()??'';if(value.isEmpty||!value.startsWith('https://'))return;final title=await web?.getTitle()??value;final next=widget.p.copy();next.history.removeWhere((e)=>e['url']==value);next.history.insert(0,{'url':value,'title':title,'visited':DateTime.now().toIso8601String()});if(next.history.length>300)next.history.removeRange(300,next.history.length);await widget.onSave(next);}
Future<void> addBookmark() async {final value=url??'';if(value.isEmpty)return;final title=await web?.getTitle()??value;final next=widget.p.copy();next.bookmarks.removeWhere((e)=>e['url']==value);next.bookmarks.insert(0,{'url':value,'title':title,'added':DateTime.now().toIso8601String()});await widget.onSave(next);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bookmark saved on this device.')));}
Future<void> injectScripts(WebUri? raw) async {final uri=Uri.tryParse(raw?.toString()??'');if(uri==null||uri.scheme!='https')return;for(final item in widget.p.scripts){final host=item['host']??'';if(item['enabled']=='true'&&host.isNotEmpty&&(uri.host==host||uri.host.endsWith('.$host'))){final code=item['code']??'';if(code.isNotEmpty)await web?.evaluateJavascript(source:code);}}}
Future<void> tap(String x){if(x.contains('.')&&!x.contains(' ')){address.text=x;go();return Future.value();}switch(x){case 'Extensions':push(Extensions(p:widget.p,onSave:widget.onSave));break;case 'Themes':push(ThemeStudio(p:widget.p,onSave:widget.onSave));break;case 'Account':push(LightAccountPage(onCloudSync:uploadSync,onCloudRestore:restoreSync));break;case 'Settings':push(Settings(p:widget.p,onSave:widget.onSave,onClear:clearBrowserData));break;case 'Music':setState(()=>{musicMounted=true;musicOpen=true;});break;case 'Notes':push(const Notes());break;case 'Bookmarks':push(SavedPages(title:'Bookmarks',items:widget.p.bookmarks,onOpen:(u){address.text=u;Navigator.pop(context);go();},onRemove:(item)async{final n=widget.p.copy();n.bookmarks.removeWhere((e)=>e['url']==item['url']);await widget.onSave(n);}));break;case 'History':push(SavedPages(title:'History',items:widget.p.history,onOpen:(u){address.text=u;Navigator.pop(context);go();},onRemove:(item)async{final n=widget.p.copy();n.history.removeWhere((e)=>e['url']==item['url']);await widget.onSave(n);},onClear:()async{final n=widget.p.copy();n.history.clear();await widget.onSave(n);}));break;case 'Downloads':push(SavedDownloads(items:widget.p.downloads,onOpen:(item)async{try{await const MethodChannel('light/download').invokeMethod('open',{'id':int.parse(item['id']??'0'),'mimeType':item['mime']??'*/*'});}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('This download is not ready or cannot be opened.')));}},onRemove:(item)async{final id=int.tryParse(item['id']??'');if(id!=null){try{await const MethodChannel('light/download').invokeMethod('remove',{'id':id});}catch(_){}}final n=widget.p.copy();n.downloads.removeWhere((e)=>e['id']==item['id']);await widget.onSave(n);}));break;case 'Weather':push(const Info('Weather','Weather service is not connected.'));break;case 'Search':setState(() { url=null; if(activeTab>=0)tabs[activeTab].url=null; web=null; });address.clear();break;}return Future.value();}
Future<void> addWidget()async{final a=TextEditingController(),b=TextEditingController();String type='Link';final ok=await showDialog<bool>(context:context,builder:(c)=>StatefulBuilder(builder:(c,s)=>AlertDialog(title:const Text('Add custom widget'),content:Column(mainAxisSize:MainAxisSize.min,children:[DropdownButton<String>(value:type,items:['Link','Note'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>s(()=>type=v??'Link')),TextField(controller:a,decoration:const InputDecoration(labelText:'Title')),TextField(controller:b,decoration:InputDecoration(labelText:type=='Link'?'URL':'Text'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Add'))])));if(ok==true&&a.text.trim().isNotEmpty&&b.text.trim().isNotEmpty){final n=widget.p.copy();n.customWidgets.add({'title':a.text.trim(),'value':b.text.trim(),'type':type});await widget.onSave(n);}a.dispose();b.dispose();}
@override void dispose(){address.dispose();super.dispose();}
@override
Widget build(BuildContext c) {
  final p = widget.p;
  return Scaffold(
    appBar: AppBar(
      backgroundColor: const Color(0xFF000000),
      title: Row(children: [
        Text('LIGHT', style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w900, color: Color(p.accent))),
        const SizedBox(width: 10),
        Expanded(child: TextField(
          controller: address,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => go(),
          decoration: InputDecoration(
            hintText: 'Search or enter address',
            filled: true,
            fillColor: Color(p.background),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            suffixIcon: IconButton(onPressed: go, icon: const Icon(Icons.search)),
          ),
        )),
      ]),
      actions: [
        if (url != null) IconButton(onPressed: addBookmark, tooltip: 'Save bookmark', icon: const Icon(Icons.bookmark_add_outlined)),
        IconButton(onPressed: newTab, tooltip: 'New tab', icon: const Icon(Icons.add_box_outlined)),
        IconButton(onPressed: () => tap('Music'), tooltip:'Music', icon: const Icon(Icons.music_note_outlined)),
        IconButton(onPressed: () => tap('Extensions'), icon: const Icon(Icons.extension_outlined)),
      ],
    ),
    body: Stack(children: [
      Column(children: [
      if (tabs.isNotEmpty)
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (int i = 0; i < tabs.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: i == activeTab ? const Color(0xFF202020) : const Color(0xFF0A0A0A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: i == activeTab ? Colors.white24 : Colors.white10),
                    ),
                    child: Row(children: [
                      Expanded(child: InkWell(
                        onTap: () => switchTab(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tabs[i].title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: i == activeTab ? Colors.white : Colors.white60)), Text(tabs[i].group, maxLines: 1, style: const TextStyle(fontSize: 9, color: Colors.white38))]),
                        ),
                      )),
                      PopupMenuButton<String>(
                        tooltip: 'Move tab to group',
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.folder_outlined, size: 17),
                        onSelected: (group) async {
                          if (group == '__new__') {
                            final name = TextEditingController();
                            final created = await showDialog<bool>(context: c, builder: (d) => AlertDialog(title: const Text('New tab group'), content: TextField(controller: name, autofocus: true, maxLength: 24, decoration: const InputDecoration(labelText: 'Group name')), actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Create'))]));
                            final value = name.text.trim(); name.dispose();
                            if (created == true && value.isNotEmpty && mounted) setState(() { if (!tabGroups.contains(value)) tabGroups.add(value); tabs[i].group = value; });
                          } else if (mounted) setState(() => tabs[i].group = group);
                        },
                        itemBuilder: (_) => [for (final group in tabGroups) PopupMenuItem(value: group, child: Text(group)), const PopupMenuDivider(), const PopupMenuItem(value: '__new__', child: Text('Create new group'))],
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                        onPressed: () => closeTab(i),
                        icon: const Icon(Icons.close, size: 15),
                      ),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      Expanded(
        child: url == null
            ? Home(p: p, notice: notice, onTap: tap, onAdd: addWidget, onWallpaper: () => push(Wallpapers(p: p, onSave: widget.onSave)))
            : Column(children: [
                if (busy) const LinearProgressIndicator(),
                Expanded(child: InAppWebView(
                  key: ValueKey('light-tab-${tabs[activeTab].id}'),
                  initialUrlRequest: URLRequest(url: WebUri(url!)),
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    thirdPartyCookiesEnabled: false,
                    useWideViewPort: p.desktop,
                    loadWithOverviewMode: p.desktop,
                    useOnDownloadStart: true,
                  ),
                  onWebViewCreated: (v) => web = v,
                  onDownloadStartRequest: (controller, request) async {
                    final uri = request.url;
                    if (!['http', 'https'].contains(uri.scheme)) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This download link is not supported.')));
                      return;
                    }
                    final rawName = request.suggestedFilename ?? (uri.pathSegments.isNotEmpty ? uri.pathSegments.last : 'download');
                    final safeName = rawName.replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_').trim().replaceAll(' ', '_');
                    final filename = safeName.isEmpty ? 'download' : safeName;
                    try {
                      final id = await const MethodChannel('light/download').invokeMethod<int>('enqueue', {
                        'url': uri.toString(),
                        'filename': filename,
                        'mimeType': request.mimeType ?? 'application/octet-stream',
                      });
                      if (id != null) {
                        final n = widget.p.copy();
                        n.downloads.insert(0, {
                          'id': '$id',
                          'name': filename,
                          'url': uri.toString(),
                          'mime': request.mimeType ?? '*/*',
                          'date': DateTime.now().toIso8601String(),
                        });
                        await widget.onSave(n);
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Downloading $filename. Check Downloads for progress.')));
                      }
                    } catch (_) {
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not start this download.')));
                    }
                  },
                  onReceivedServerTrustAuthRequest: (controller, challenge) async =>
                      ServerTrustAuthResponse(action: ServerTrustAuthResponseAction.CANCEL),
                  onLoadStart: (v, u) {
                    if (mounted) setState(() {
                      busy = true;
                      address.text = u?.toString() ?? address.text;
                      if (activeTab >= 0 && u != null) tabs[activeTab].url = u.toString();
                    });
                  },
                  onLoadStop: (v, u) async {
                    final title = await v.getTitle();
                    if (mounted) setState(() {
                      busy = false;
                      address.text = u?.toString() ?? address.text;
                      if (activeTab >= 0) {
                        tabs[activeTab].url = u?.toString() ?? tabs[activeTab].url;
                        final resolved = title?.trim();
                        tabs[activeTab].title = resolved?.isNotEmpty == true ? resolved! : (u?.host ?? 'Tab');
                      }
                    });
                    await recordVisit(u);
                    await injectScripts(u);
                  },
                  onProgressChanged: (v, n) {
                    if (mounted) setState(() => busy = n < 100);
                  },
                )),
              ]),
      ),
      ]),
      if(musicMounted) Positioned.fill(child:Offstage(offstage:!musicOpen,child:MusicPlayer(onTrackChanged:(t)async{final n=widget.p.copy();n.nowPlaying=t;await widget.onSave(n);},onClose:()=>setState(()=>musicOpen=false)))),
    ]),
    bottomNavigationBar: url == null
        ? null
        : SafeArea(child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(onPressed: () => web?.goBack(), icon: const Icon(Icons.arrow_back)),
              IconButton(onPressed: () => web?.goForward(), icon: const Icon(Icons.arrow_forward)),
              IconButton(onPressed: () => setState(() { url = null; if (activeTab >= 0) tabs[activeTab].url = null; }), icon: const Icon(Icons.home)),
              IconButton(onPressed: () => web?.reload(), icon: const Icon(Icons.refresh)),
            ],
          )),
  );
}
}

class Home extends StatefulWidget{const Home({super.key,required this.p,required this.onTap,required this.onAdd,required this.onWallpaper,this.notice});final P p;final Future<void> Function(String) onTap;final VoidCallback onAdd,onWallpaper;final String? notice;@override State<Home> createState()=>_HomeState();}
class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final AnimationController a = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();
  VideoPlayerController? videoController;
  @override void initState(){super.initState();_loadVideo(widget.p.video);}
  Future<void> _loadVideo(String path) async {if(path.isEmpty||!File(path).existsSync())return;final v=VideoPlayerController.file(File(path));try{await v.initialize();await v.setLooping(true);await v.setVolume(0);await v.play();if(!mounted){await v.dispose();return;}setState(()=>videoController=v);}catch(_){await v.dispose();}}
  @override void didUpdateWidget(covariant Home oldWidget){super.didUpdateWidget(oldWidget);if(oldWidget.p.video!=widget.p.video){videoController?.dispose();videoController=null;_loadVideo(widget.p.video);}}
  @override void dispose() { a.dispose(); videoController?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    final p = widget.p;
    final colors = wallColors(p.wallpaper);
    return AnimatedBuilder(animation: a, builder: (context, child) {
      return Stack(fit: StackFit.expand, children: [
        if (p.custom.isNotEmpty && File(p.custom).existsSync())
          Image.file(File(p.custom), fit: BoxFit.cover)
        else if (videoController?.value.isInitialized == true)
          FittedBox(fit: BoxFit.cover, child: SizedBox(width: videoController!.value.size.width, height: videoController!.value.size.height, child: VideoPlayer(videoController!)))
        else if (p.live)
          CustomPaint(painter: LivePaint(colors, a.value))
        else
          CustomPaint(painter: StockPaint(p.wallpaper)),
        Container(color: Colors.black.withValues(alpha: .38)),
        SafeArea(child: Row(children:[Container(width:58,color:const Color(0xFF000000),child:Column(children:[const SizedBox(height:12),SvgPicture.asset('assets/light_logo.svg',width:32,height:32),const SizedBox(height:24),IconButton(tooltip:'Home',onPressed:()=>widget.onTap('Search'),icon:const Icon(Icons.home_filled)),IconButton(tooltip:'Bookmarks',onPressed:()=>widget.onTap('Bookmarks'),icon:const Icon(Icons.bookmark_outline)),IconButton(tooltip:'History',onPressed:()=>widget.onTap('History'),icon:const Icon(Icons.history)),IconButton(tooltip:'Downloads',onPressed:()=>widget.onTap('Downloads'),icon:const Icon(Icons.download_outlined)),const Spacer(),IconButton(tooltip:'Account',onPressed:()=>widget.onTap('Account'),icon:const Icon(Icons.person_outline)),IconButton(tooltip:'Music',onPressed:()=>widget.onTap('Music'),icon:const Icon(Icons.music_note_outlined)),IconButton(tooltip:'Settings',onPressed:()=>widget.onTap('Settings'),icon:const Icon(Icons.settings_outlined)),const SizedBox(height:10)])),Expanded(child:ListView(padding:const EdgeInsets.all(20),children:[
          Row(children: [
            Row(children:[SvgPicture.asset('assets/light_logo.svg',width:38,height:38),const SizedBox(width:12),const Text('LIGHT',style:TextStyle(fontSize:25,fontWeight:FontWeight.w800,letterSpacing:5,color:Colors.white))]),
            const Spacer(),
          ]),
          const SizedBox(height: 18),
          if (p.musicBarEnabled) SizedBox(height:p.musicBarSize,child:Material(color:Colors.white.withValues(alpha:.10),borderRadius:BorderRadius.circular(18),child:InkWell(borderRadius:BorderRadius.circular(18),onTap:()=>widget.onTap('Music'),child:Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[const Icon(Icons.music_note_rounded),const SizedBox(width:12),Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[Text('NOW PLAYING',style:TextStyle(fontSize:9,letterSpacing:1.5,color:Colors.white70)),Text(p.nowPlaying.isEmpty?'YouTube Music':p.nowPlaying,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w600))])),const Icon(Icons.open_in_new,size:17)]))))),
          if (widget.notice != null) Padding(padding: const EdgeInsets.all(12), child: Text(widget.notice!)),
          const SizedBox(height: 20),
          if (p.widgetsEnabled) Row(children: [
            const Text('YOUR SPACE', style: TextStyle(letterSpacing: 2, fontSize: 11)),
            const Spacer(),
            TextButton.icon(onPressed: widget.onAdd, icon: const Icon(Icons.add), label: const Text('Add widget')),
          ]),
          if (p.widgetsEnabled) GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 150*p.widgetScale, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.12),
            itemCount: p.widgets.length + p.customWidgets.length,
            itemBuilder: (context, i) {
              if (i < p.widgets.length) {
                final name = p.widgets[i];
                return Tile(name, Color(p.accent), () => widget.onTap(name), surface: p.glass ? Color(p.glassColor).withValues(alpha:p.glassOpacity) : Color(p.surface), glassBlur: p.glass ? p.glassBlur : 0);
              }
              final item = p.customWidgets[i - p.widgets.length];
              return Tile(item['title'] ?? 'Custom', Color(p.accent), () {
                if (item['type'] == 'Link') {
                  final target = item['value'] ?? '';
                  widget.onTap(target);
                } else {
                  showDialog(context: context, builder: (_) => AlertDialog(title: Text(item['title'] ?? 'Note'), content: Text(item['value'] ?? '')));
                }
              }, icon: item['type'] == 'Link' ? Icons.link : Icons.sticky_note_2, surface: p.glass ? Color(p.glassColor).withValues(alpha:p.glassOpacity) : Color(p.surface), glassBlur: p.glass ? p.glassBlur : 0);
            },
          ),
          if (p.showWatermark) const Align(alignment:Alignment.centerRight,child:Padding(padding:EdgeInsets.only(top:18),child:Text('LIGHT',style:TextStyle(letterSpacing:3,color:Colors.white38,fontWeight:FontWeight.w700)))),
        ]))])),
      ]);
    });
  }
}
class StockPaint extends CustomPainter {
 StockPaint(this.name);final String name;
 @override void paint(Canvas c,Size s){final colors=wallColors(name);final r=Offset.zero&s;c.drawRect(r,Paint()..shader=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors).createShader(r));final w=s.width,h=s.height;
 if(['Aurora','Dream','Nebula'].contains(name)){for(int i=0;i<24;i++){final x=w*((i*37%97)/100),y=h*((i*53%93)/100),rad=w*(.008+(i%4)*.012);c.drawCircle(Offset(x,y),rad,Paint()..color=Colors.white.withValues(alpha:.035+(i%3)*.02));}final center=Offset(w*.72,h*.35);final rect=Rect.fromCircle(center:center,radius:w*.43);c.drawCircle(center,w*.43,Paint()..shader=RadialGradient(colors:[Colors.white.withValues(alpha:.19),Colors.transparent]).createShader(rect));}
 if(name=='Solar'||name=='Afterglow'){final center=Offset(w*.73,h*.35);final rect=Rect.fromCircle(center:center,radius:w*.26);c.drawCircle(center,w*.26,Paint()..shader=RadialGradient(colors:[const Color(0xFFFFD7A1),const Color(0xFFDF795F).withValues(alpha:.08)]).createShader(rect));for(int i=0;i<5;i++){final y=h*(.62+i*.075);final path=Path()..moveTo(0,y)..quadraticBezierTo(w*.5,y-h*.12,w,y+h*.03)..lineTo(w,h)..lineTo(0,h)..close();c.drawPath(path,Paint()..color=Colors.black.withValues(alpha:.10+i*.035));}}
 if(name=='Glass tide'){for(int i=0;i<6;i++){final y=h*(.25+i*.13);final path=Path()..moveTo(0,y)..cubicTo(w*.3,y-h*.12,w*.65,y+h*.14,w,y-h*.03);c.drawPath(path,Paint()..style=PaintingStyle.stroke..strokeWidth=2+i*2..color=Colors.white.withValues(alpha:.07+i*.015));}}
 if(name=='Nocturne'){for(int i=0;i<55;i++){final x=w*((i*37%97)/100),y=h*((i*53%93)/100);c.drawCircle(Offset(x,y),i%5==0?1.8:1,Paint()..color=Colors.white.withValues(alpha:.3+(i%4)*.1));}}
 }
 @override bool shouldRepaint(covariant StockPaint old)=>old.name!=name;
}
class Tile extends StatelessWidget {
  const Tile(this.name, this.accent, this.onTap, {super.key, this.icon, this.surface = const Color(0xFF080808), this.glassBlur = 0});
  final String name;
  final Color accent;
  final VoidCallback onTap;
  final IconData? icon;
  final Color surface;
  final double glassBlur;
  @override Widget build(BuildContext context) {
    const icons = {
      'Clock': Icons.schedule, 'Search': Icons.search, 'Bookmarks': Icons.bookmark_outline,
      'History': Icons.history, 'Downloads': Icons.download_outlined, 'Extensions': Icons.extension_outlined,
      'Notes': Icons.sticky_note_2_outlined, 'Weather': Icons.cloud_outlined, 'Music': Icons.music_note,
      'Themes': Icons.palette_outlined, 'Settings': Icons.settings_outlined,
    };
    return ClipRRect(borderRadius: BorderRadius.circular(23), child: BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: glassBlur, sigmaY: glassBlur), child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(23),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(23),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: Colors.white.withValues(alpha: .13)),
            color: surface,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 8))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 38, height: 38, decoration: BoxDecoration(color: const Color(0xFF111111), borderRadius: BorderRadius.circular(12)), child: Icon(icon ?? icons[name] ?? Icons.widgets_outlined, color: Colors.white, size: 20)),
              const Spacer(),
              if (name == 'Clock')
                StreamBuilder<DateTime>(
                  stream: Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
                  builder: (context, snapshot) => Text(TimeOfDay.fromDateTime(snapshot.data ?? DateTime.now()).format(context), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -.5)),
                ),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: .1)),
            ]),
          ),
        ),
      ),
    )));
  }
}
List<Color> wallColors(String n)=>switch(n){'Nebula'=>[const Color(0xFF090D25),const Color(0xFF4D326F),const Color(0xFF111B3B)],'Glass tide'=>[const Color(0xFF082A3A),const Color(0xFF287C89),const Color(0xFF091A31)],'Solar'=>[const Color(0xFF341A32),const Color(0xFFB45D4E),const Color(0xFF202A46)],'Nocturne'=>[const Color(0xFF050913),const Color(0xFF17263D),const Color(0xFF090D19)],'Afterglow'=>[const Color(0xFF40223F),const Color(0xFFD47A68),const Color(0xFF202D4A)],'Dusk'=>[const Color(0xFF291B3D),const Color(0xFFB56C62)],'Deep ocean'=>[const Color(0xFF061B2A),const Color(0xFF126477)],'Mono'=>[const Color(0xFF000000),const Color(0xFF000000)],'Dream'=>[const Color(0xFF182E4A),const Color(0xFF766A9B)],_=>[const Color(0xFF071B2B),const Color(0xFF167D83),const Color(0xFF151B39)]};
class LivePaint extends CustomPainter{LivePaint(this.colors,this.t);final List<Color> colors;final double t;@override void paint(Canvas c,Size s){final r=Offset.zero&s;c.drawRect(r,Paint()..shader=LinearGradient(colors:colors).createShader(r));for(int i=0;i<3;i++){final x=s.width*(.2+.6*(math.sin(t*6+i*2)+1)/2),y=s.height*(.2+.6*(math.cos(t*6+i*2)+1)/2),rad=s.shortestSide*.23,rect=Rect.fromCircle(center:Offset(x,y),radius:rad);c.drawCircle(Offset(x,y),rad,Paint()..shader=RadialGradient(colors:[colors[i%colors.length].withValues(alpha:.4),Colors.transparent]).createShader(rect));}}@override bool shouldRepaint(covariant LivePaint o)=>o.t!=t;}
class ThemeStudio extends StatefulWidget {
  const ThemeStudio({super.key, required this.p, required this.onSave});
  final P p;
  final Future<void> Function(P) onSave;
  @override
  State<ThemeStudio> createState() => _ThemeState();
}

class _ThemeState extends State<ThemeStudio> {
  late P v = widget.p.copy();
  bool busy = false;

  Future<void> save() async {
    await widget.onSave(v.copy());
    if (mounted) setState(() {});
  }

  int channel(int shift) => (v.accent >> shift) & 255;

  Future<void> exportTheme() async {
    final data = <String, dynamic>{
      'format': 'light-theme',
      'version': 1,
      'accent': v.accent,
      'background': v.background,
      'surface': v.surface,
      'glass':v.glass,'glassColor':v.glassColor,'glassOpacity':v.glassOpacity,'glassBlur':v.glassBlur,
      'font': v.font,
      'wallpaper': v.wallpaper,
      'live': v.live,
      'desktop': v.desktop,
      'widgets': v.widgets,
      'customWidgets': v.customWidgets,
    };
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Export LIGHT theme',
        fileName: 'light-theme.json',
        bytes: Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(data))),
      );
      if (mounted && path != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Theme export saved.')));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not export theme.')));
    }
  }

  Future<void> importTheme() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final picked = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
      final bytes = picked?.files.single.bytes;
      if (bytes == null) return;
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map || decoded['format'] != 'light-theme' || decoded['version'] != 1) {
        throw const FormatException('Unsupported theme file');
      }
      final next = widget.p.copy();
      int readColor(String key, int fallback) {
        final value = decoded[key];
        return value is int && value >= 0 && value <= 0xFFFFFFFF ? value : fallback;
      }
      next.accent = readColor('accent', next.accent);
      next.background = readColor('background', next.background);
      next.surface = readColor('surface', next.surface);
      next.glassColor = readColor('glassColor', next.glassColor);
      if (decoded['glass'] is bool) next.glass = decoded['glass'] as bool;
      if (decoded['glassOpacity'] is num) next.glassOpacity = (decoded['glassOpacity'] as num).toDouble().clamp(0.04,0.55).toDouble();
      if (decoded['glassBlur'] is num) next.glassBlur = (decoded['glassBlur'] as num).toDouble().clamp(0,32).toDouble();
      final font = decoded['font'];
      if (font is String && ['Roboto', 'serif', 'monospace'].contains(font)) next.font = font;
      final wallpaper = decoded['wallpaper'];
      const allowedWalls = ['Aurora','Dusk','Deep ocean','Mono','Dream','Nebula','Glass tide','Solar','Nocturne','Afterglow'];
      if (wallpaper is String && allowedWalls.contains(wallpaper)) next.wallpaper = wallpaper;
      if (decoded['live'] is bool) next.live = decoded['live'] as bool;
      if (decoded['desktop'] is bool) next.desktop = decoded['desktop'] as bool;
      final widgets = decoded['widgets'];
      const allowedWidgets = ['Clock','Search','Bookmarks','History','Downloads','Extensions','Notes','Music','Themes','Account','Settings','Weather'];
      if (widgets is List && widgets.every((e) => e is String && allowedWidgets.contains(e))) {
        next.widgets = widgets.cast<String>().toSet().toList();
      }
      final custom = decoded['customWidgets'];
      if (custom is List && custom.length <= 30 && custom.every((e) => e is Map && e['title'] is String && e['value'] is String && ['Link','Note'].contains(e['type']))) {
        next.customWidgets = custom.map((e) => Map<String, String>.from(e as Map)).toList();
      }
      v = next;
      await widget.onSave(v.copy());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Theme imported.')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid or unsupported LIGHT theme file.')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
    appBar: AppBar(
      title: const Text('Appearance'),
      actions: [
        IconButton(tooltip: 'Import theme', onPressed: busy ? null : importTheme, icon: const Icon(Icons.file_open)),
        IconButton(tooltip: 'Export theme', onPressed: busy ? null : exportTheme, icon: const Icon(Icons.ios_share)),
      ],
    ),
    body: Row(children:[
      if (MediaQuery.sizeOf(c).width >= 600) NavigationRail(backgroundColor:const Color(0xFF050505),selectedIndex:2,labelType:NavigationRailLabelType.none,onDestinationSelected:(i){if(i==0)Navigator.pop(c);},destinations:const [NavigationRailDestination(icon:Icon(Icons.home_outlined),label:Text('Home')),NavigationRailDestination(icon:Icon(Icons.search),label:Text('Search')),NavigationRailDestination(icon:Icon(Icons.tune),label:Text('Customize')),NavigationRailDestination(icon:Icon(Icons.bookmark_outline),label:Text('Saved')),NavigationRailDestination(icon:Icon(Icons.person_outline),label:Text('Account'))]),
      Expanded(child:ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF080808), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF242424))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('COLOUR WHEEL', style: TextStyle(letterSpacing: 2)),
        Center(child: HueWheel(color: Color(v.accent), onChanged: (x) { v.accent = (channel(24) << 24) | (x & 0xFFFFFF); save(); })),
        TextField(
          key: ValueKey('hex-${v.accent}'),
          controller: TextEditingController(text: '#${(v.accent & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'),
          decoration: const InputDecoration(labelText: 'Accent HEX colour'),
          onSubmitted: (s) {
            final x = int.tryParse(s.trim().replaceAll('#', ''), radix: 16);
            if (x != null && x <= 0xFFFFFF) { v.accent = (channel(24) << 24) | x; save(); }
          },
        ),
        const SizedBox(height: 14),
        const Text('RGB CONTROLS', style: TextStyle(letterSpacing: 2)),
        for (final item in [(16, 'Red'), (8, 'Green'), (0, 'Blue')])
          Row(children: [
            SizedBox(width: 58, child: Text(item.$2)),
            Expanded(child: Slider(
              value: channel(item.$1).toDouble(), min: 0, max: 255, divisions: 255,
              onChanged: (x) { v.accent = (v.accent & ~(255 << item.$1)) | (x.round() << item.$1); save(); },
            )),
            SizedBox(width: 34, child: Text('${channel(item.$1)}', textAlign: TextAlign.end)),
          ]),
        const SizedBox(height: 8),
        const Text('ACCENT OPACITY'),
        Slider(
          value: channel(24).toDouble().clamp(40, 255), min: 40, max: 255, divisions: 215,
          onChanged: (x) { v.accent = (v.accent & 0xFFFFFF) | (x.round() << 24); save(); },
        ),
        ])),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF080808), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF242424))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('INTERFACE SURFACES', style: TextStyle(letterSpacing: 1.5)),
        const SizedBox(height: 8),
        TextField(key: ValueKey('background-${v.background}'), controller: TextEditingController(text: '#${(v.background & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'), decoration: const InputDecoration(labelText: 'Background HEX'), onSubmitted: (s) { final x = int.tryParse(s.trim().replaceAll('#', ''), radix: 16); if (x != null && x <= 0xFFFFFF) { v.background = 0xFF000000 | x; save(); } }),
        TextField(key: ValueKey('surface-${v.surface}'), controller: TextEditingController(text: '#${(v.surface & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}'), decoration: const InputDecoration(labelText: 'Panel / tile HEX'), onSubmitted: (s) { final x = int.tryParse(s.trim().replaceAll('#', ''), radix: 16); if (x != null && x <= 0xFFFFFF) { v.surface = 0xFF000000 | x; save(); } }),
        const SizedBox(height: 8),
        Row(children: [Expanded(child: OutlinedButton(onPressed: () { v.background = 0xFF000000; save(); }, child: const Text('Pure black'))), const SizedBox(width: 8), Expanded(child: OutlinedButton(onPressed: () { v.surface = 0xFF0A0A0A; save(); }, child: const Text('Soft panels')))]),
        ])),
        const SizedBox(height: 18),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF080808), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF242424))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('LIQUID GLASS', style: TextStyle(letterSpacing: 1.5)),
          SwitchListTile(contentPadding: EdgeInsets.zero,value:v.glass,title:const Text('Enable liquid glass'),onChanged:(x){v.glass=x;save();}),
          Text('Glass colour · #${(v.glassColor & 0xFFFFFF).toRadixString(16).padLeft(6,'0').toUpperCase()}'),
          HueWheel(color:Color(v.glassColor),onChanged:(x){v.glassColor=x;save();}),
          Row(children:[const SizedBox(width:90,child:Text('Opacity')),Expanded(child:Slider(value:v.glassOpacity,min:0.04,max:0.55,onChanged:(x){v.glassOpacity=x;save();})),Text('${(v.glassOpacity*100).round()}%')]),
          Row(children:[const SizedBox(width:90,child:Text('Blur')),Expanded(child:Slider(value:v.glassBlur,min:0,max:32,divisions:32,onChanged:(x){v.glassBlur=x;save();})),Text('${v.glassBlur.round()}')]),
          Container(height:62,decoration:BoxDecoration(color:Color(v.glassColor).withValues(alpha:v.glassOpacity),borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white24)),child:Center(child:Text('LIVE GLASS PREVIEW',style:TextStyle(letterSpacing:2,color:Colors.white.withValues(alpha:.9))))),
        ])),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: const Color(0xFF080808), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF242424))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('HOMEPAGE WIDGETS  ·  MANAGE & REORDER', style: TextStyle(letterSpacing: 1.2)),
        const SizedBox(height: 8),
        Row(children: [const SizedBox(width: 90, child: Text('Widget size')), Expanded(child: Slider(value: v.widgetScale, min: 0.72, max: 1.65, divisions: 18, label: v.widgetScale < 1 ? 'Compact' : v.widgetScale > 1.35 ? 'Large' : 'Normal', onChanged: (x) { v.widgetScale = x; save(); }))]),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: true,
          onReorder: (oldIndex, newIndex) {
            if (newIndex > oldIndex) newIndex--;
            final item = v.widgets.removeAt(oldIndex);
            v.widgets.insert(newIndex, item);
            save();
          },
          children: [
            for (final name in v.widgets)
              SwitchListTile(
                key: ValueKey(name),
                value: true,
                title: Text(name),
                onChanged: (on) { if (!on) v.widgets.remove(name); save(); },
              ),
          ],
        ),
        ...['Clock','Search','Bookmarks','History','Downloads','Extensions','Notes','Music','Themes','Account','Settings','Weather']
          .where((name) => !v.widgets.contains(name))
          .map((name) => SwitchListTile(
            key: ValueKey('disabled-$name'),
            value: false,
            title: Text(name),
            onChanged: (on) { if (on) v.widgets.add(name); save(); },
          )),
        DropdownButtonFormField<String>(
          value: v.font,
          decoration: const InputDecoration(labelText: 'Font'),
          items: ['Roboto','serif','monospace'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (s) { v.font = s ?? 'Roboto'; save(); },
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => Wallpapers(p: v, onSave: widget.onSave))), child: const Text('Change wallpaper')),
        OutlinedButton.icon(onPressed: exportTheme, icon: const Icon(Icons.ios_share), label: const Text('Export theme')),
        OutlinedButton.icon(onPressed: importTheme, icon: const Icon(Icons.file_open), label: const Text('Import theme')),
        ])),
      ],
    )),
    ]),
  );
}
class HueWheel extends StatelessWidget{const HueWheel({super.key,required this.color,required this.onChanged});final Color color;final ValueChanged<int> onChanged;void pick(Offset p){final dx=p.dx-120,dy=p.dy-120,h=(math.atan2(dy,dx)*180/math.pi+360)%360;onChanged(0xFF000000|(HSVColor.fromAHSV(1,h,1,1).toColor().value&0xFFFFFF));}@override Widget build(BuildContext c)=>GestureDetector(onPanDown:(d)=>pick(d.localPosition),onPanUpdate:(d)=>pick(d.localPosition),child:CustomPaint(size:const Size(240,240),painter:WheelPaint(color)));}
class WheelPaint extends CustomPainter{WheelPaint(this.color);final Color color;@override void paint(Canvas c,Size s){final o=Offset(s.width/2,s.height/2),r=s.width*.43;for(int i=0;i<360;i++){final a=i*math.pi/180;c.drawLine(o+Offset(math.cos(a)*(r-8),math.sin(a)*(r-8)),o+Offset(math.cos(a)*(r+8),math.sin(a)*(r+8)),Paint()..color=HSVColor.fromAHSV(1,i.toDouble(),1,1).toColor()..strokeWidth=2);}c.drawCircle(o,r-22,Paint()..color=color);c.drawCircle(o,r-22,Paint()..style=PaintingStyle.stroke..color=Colors.white70..strokeWidth=2);}@override bool shouldRepaint(covariant WheelPaint o)=>o.color!=color;}
class WidgetSettings extends StatefulWidget{
 const WidgetSettings({super.key,required this.p,required this.onSave});
 final P p;final Future<void> Function(P) onSave;
 @override State<WidgetSettings> createState()=>_WidgetSettingsState();
}
class _WidgetSettingsState extends State<WidgetSettings>{
 late P v=widget.p.copy();
 Future<void> save()async{await widget.onSave(v.copy());if(mounted)setState((){});}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Homepage widgets')),body:ListView(padding:const EdgeInsets.all(16),children:[
  SwitchListTile(value:v.widgetsEnabled,title:const Text('Enable homepage widgets'),subtitle:const Text('Hide or show all widgets together'),onChanged:(x){v.widgetsEnabled=x;save();}),
  const SizedBox(height:8),
  const Text('WIDGET SIZE',style:TextStyle(letterSpacing:1.5)),
  Slider(value:v.widgetScale,min:.72,max:1.65,divisions:18,label:v.widgetScale.toStringAsFixed(2),onChanged:(x){v.widgetScale=x;save();}),
  const Text('Drag to reorder widgets. Changes are reflected on the homepage.'),
  ReorderableListView(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),buildDefaultDragHandles:true,onReorder:(a,b){if(b>a)b--;final item=v.widgets.removeAt(a);v.widgets.insert(b,item);save();},children:[for(final name in v.widgets)ListTile(key:ValueKey(name),leading:const Icon(Icons.drag_handle),title:Text(name),trailing:IconButton(icon:const Icon(Icons.remove_circle_outline),onPressed:(){v.widgets.remove(name);save();}))]),
  const Divider(),
  const Text('AVAILABLE WIDGETS',style:TextStyle(letterSpacing:1.5)),
  ...['Clock','Search','Bookmarks','History','Downloads','Extensions','Notes','Music','Themes','Account','Settings','Weather'].where((x)=>!v.widgets.contains(x)).map((x)=>ListTile(title:Text(x),leading:const Icon(Icons.widgets_outlined),trailing:IconButton(icon:const Icon(Icons.add_circle_outline),onPressed:(){v.widgets.add(x);save();}))),
  const Divider(),
  FilledButton.icon(onPressed:()async{final title=TextEditingController(),value=TextEditingController();String kind='Link';final ok=await showDialog<bool>(context:c,builder:(d)=>StatefulBuilder(builder:(d,setD)=>AlertDialog(title:const Text('Add a custom widget'),content:Column(mainAxisSize:MainAxisSize.min,children:[DropdownButton<String>(value:kind,items:const [DropdownMenuItem(value:'Link',child:Text('Website shortcut')),DropdownMenuItem(value:'Note',child:Text('Note'))],onChanged:(x)=>setD(()=>kind=x??'Link')),TextField(controller:title,decoration:const InputDecoration(labelText:'Widget title')),TextField(controller:value,decoration:InputDecoration(labelText:kind=='Link'?'Website URL':'Note text'))]),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Add'))])));if(ok==true&&title.text.trim().isNotEmpty&&value.text.trim().isNotEmpty){v.customWidgets.add({'title':title.text.trim(),'value':value.text.trim(),'type':kind});await save();}title.dispose();value.dispose();},icon:const Icon(Icons.add),label:const Text('Add custom widget')),
  for(final item in v.customWidgets)ListTile(title:Text(item['title']??'Custom'),subtitle:Text(item['type']??'Widget'),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:(){v.customWidgets.remove(item);save();})),
 ]));
}
class Wallpapers extends StatelessWidget{
 const Wallpapers({super.key,required this.p,required this.onSave});
 final P p;final Future<void> Function(P) onSave;
 Future<void> apply(BuildContext c,P next)async{await onSave(next);if(c.mounted)Navigator.pop(c);}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('LIGHT Wallpapers')),body:ListView(padding:const EdgeInsets.all(16),children:[
  const Text('NORMAL WALLPAPERS',style:TextStyle(letterSpacing:1.5,fontWeight:FontWeight.w700)),
  ...['Aurora','Dusk','Deep ocean','Mono','Dream','Nebula','Glass tide','Solar','Nocturne','Afterglow'].map((name)=>ListTile(leading:ClipRRect(borderRadius:BorderRadius.circular(12),child:SizedBox(width:58,height:58,child:CustomPaint(painter:StockPaint(name)))),title:Text(name),subtitle:Text(name==p.wallpaper?'Currently selected':'LIGHT original artwork'),trailing:name==p.wallpaper?const Icon(Icons.check_circle):null,onTap:(){final n=p.copy();n.wallpaper=name;n.custom='';n.video='';n.live=false;apply(c,n);})),
  ListTile(leading:const Icon(Icons.image),title:const Text('Choose image from device'),onTap:()async{final f=await FilePicker.platform.pickFiles(type:FileType.image);final path=f?.files.single.path;if(path==null)return;final ext=path.contains('.')?path.split('.').last:'img';final dir=await getApplicationDocumentsDirectory();final dest=File('${dir.path}/light_wallpaper_${DateTime.now().millisecondsSinceEpoch}.$ext');await File(path).copy(dest.path);final n=p.copy();n.custom=dest.path;n.video='';n.live=false;await apply(c,n);}),
  const Divider(height:32),
  const Text('LIVE WALLPAPERS',style:TextStyle(letterSpacing:1.5,fontWeight:FontWeight.w700)),
  ListTile(leading:const Icon(Icons.movie_creation_outlined),title:const Text('Choose live video wallpaper'),subtitle:const Text('Muted, looping video stored on this device'),onTap:()async{final f=await FilePicker.platform.pickFiles(type:FileType.video);final path=f?.files.single.path;if(path==null)return;final ext=path.contains('.')?path.split('.').last:'mp4';final dir=await getApplicationDocumentsDirectory();final dest=File('${dir.path}/light_wallpaper_${DateTime.now().millisecondsSinceEpoch}.$ext');await File(path).copy(dest.path);final n=p.copy();n.video=dest.path;n.custom='';n.live=false;await apply(c,n);}),
  SwitchListTile(value:p.live,title:const Text('Animated LIGHT wallpaper'),onChanged:(v){final n=p.copy();n.live=v;n.custom='';n.video='';apply(c,n);}),
 ]));
}
class Extensions extends StatefulWidget{const Extensions({super.key,required this.p,required this.onSave});final P p;final Future<void> Function(P) onSave;@override State<Extensions> createState()=>_ExtState();}
class _ExtState extends State<Extensions> {
  Future<void> addScript() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['js'],
    );
    final path = picked?.files.single.path;
    if (path == null) return;
    final code = await File(path).readAsString();
    if (code.trim().isEmpty || code.length > 50000) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Script must contain code and stay under 50 KB.')),
        );
      }
      return;
    }
    if (widget.p.scripts.length >= 20) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('LIGHT allows up to 20 scripts.')),
        );
      }
      return;
    }
    final host = TextEditingController();
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Choose one website'),
        content: TextField(
          controller: host,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Website domain',
            hintText: 'example.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Install'),
          ),
        ],
      ),
    );
    final domain = host.text.trim().toLowerCase();
    host.dispose();
    final parts = domain.split('.');
    final validDomain = parts.length >= 2 &&
        parts.every((part) => part.isNotEmpty && part.runes.every((rune) =>
            (rune >= 97 && rune <= 122) ||
            (rune >= 48 && rune <= 57) ||
            rune == 45));
    if (!mounted || approved != true) return;
    if (!validDomain) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a domain such as example.com.')),
      );
      return;
    }
    final next = widget.p.copy();
    next.scripts.add({
      'name': path.split(Platform.pathSeparator).last,
      'host': domain,
      'code': code,
      'enabled': 'true',
    });
    await widget.onSave(next);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('LIGHT Extensions')),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Icon(Icons.extension, size: 44),
            const Text(
              'LIGHT Script extensions',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Install a JavaScript content script and approve exactly one website domain. '
              'Scripts run after that HTTPS page loads. This is a limited LIGHT script '
              'feature, not Chrome or Firefox extension compatibility. Only install '
              'code you trust.',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: addScript,
              icon: const Icon(Icons.add),
              label: const Text('Install .js script'),
            ),
            const Divider(height: 28),
            const Text('INSTALLED SCRIPTS',
                style: TextStyle(letterSpacing: 1.5, fontSize: 11)),
            if (widget.p.scripts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No scripts installed.'),
              ),
            for (final item in widget.p.scripts)
              ListTile(
                title: Text(item['name'] ?? 'Script'),
                subtitle: Text('HTTPS only • ' + (item['host'] ?? '')),
                leading: Switch(value:item['enabled']=='true',onChanged:(enabled)async{final next=widget.p.copy();final index=next.scripts.indexWhere((e)=>e['name']==item['name']&&e['host']==item['host']);if(index>=0)next.scripts[index]['enabled']=enabled?'true':'false';await widget.onSave(next);if(mounted)setState((){});}),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final next = widget.p.copy();
                    next.scripts.removeWhere((e)=>e['name']==item['name']&&e['host']==item['host']);
                    await widget.onSave(next);
                    if (mounted) setState(() {});
                  },
                ),
              ),
            const Divider(height: 28),
            const Text(
              'Chrome .crx, Firefox .xpi and full .zip packages are not supported yet.',
            ),
          ],
        ),
      );
}
class Settings extends StatefulWidget{
 const Settings({super.key,required this.p,required this.onSave,required this.onClear});
 final P p;final Future<void> Function(P) onSave;final Future<void> Function() onClear;
 @override State<Settings> createState()=>_SettingsState();
}
class _SettingsState extends State<Settings>{
 late P p=widget.p.copy();
 Future<void> save(P next)async{await widget.onSave(next);if(mounted)setState(()=>p=next);}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Settings')),body:ListView(children:[
  const Padding(padding:EdgeInsets.fromLTRB(16,18,16,6),child:Text('CUSTOMISATION',style:TextStyle(letterSpacing:1.8,fontWeight:FontWeight.w700,color:Colors.white70))),
  ListTile(leading:const Icon(Icons.palette_outlined),title:const Text('Themes & appearance'),subtitle:const Text('Colours, liquid glass and fonts'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ThemeStudio(p:p,onSave:save)))),
  ListTile(leading:const Icon(Icons.wallpaper_outlined),title:const Text('Wallpaper'),subtitle:const Text('Normal and live wallpapers'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>Wallpapers(p:p,onSave:save)))),
  ListTile(leading:const Icon(Icons.widgets_outlined),title:const Text('Widgets'),subtitle:const Text('Enable, resize, add and arrange homepage widgets'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>WidgetSettings(p:p,onSave:save)))),
  ListTile(leading:const Icon(Icons.storefront_outlined),title:const Text('Theme store'),subtitle:const Text('Browse, apply and publish community themes for free'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ThemeStorePage(p:p,onSave:save)))),
  ListTile(leading:const Icon(Icons.music_note),title:const Text('YouTube Music'),subtitle:const Text('Open the real YouTube Music service'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>MusicPlayer(onTrackChanged:(t)async{final n=p.copy();n.nowPlaying=t;await save(n);})))),
  SwitchListTile(value:p.desktop,title:const Text('Desktop site mode'),onChanged:(v){final n=p.copy();n.desktop=v;save(n);}),
  SwitchListTile(value:p.widgetsEnabled,title:const Text('Show homepage widgets'),subtitle:const Text('Turn the complete widget area on or off'),onChanged:(v){final n=p.copy();n.widgetsEnabled=v;save(n);}),
  SwitchListTile(value:p.showWatermark,title:const Text('Show LIGHT watermark'),subtitle:const Text('Display small LIGHT branding on the homepage'),onChanged:(v){final n=p.copy();n.showWatermark=v;save(n);}),
  SwitchListTile(value:p.musicBarEnabled,title:const Text('Show music bar on homepage'),onChanged:(v){final n=p.copy();n.musicBarEnabled=v;save(n);}),
  ListTile(title:const Text('Music bar size'),subtitle:Slider(value:p.musicBarSize,min:48,max:104,divisions:14,onChanged:(v){final n=p.copy();n.musicBarSize=v;save(n);})),
  const ListTile(title:Text('LIGHT Search'),subtitle:Text('Independent search index is not connected.')),
  const ListTile(title:Text('Extensions'),subtitle:Text('LIGHT JavaScript content scripts; Chrome and Firefox packages are not supported.')),
  ListTile(leading:const Icon(Icons.cleaning_services_outlined),title:const Text('Clear browsing data'),subtitle:const Text('Clear history, cache and cookies. Bookmarks stay.'),onTap:()async{final ok=await showDialog<bool>(context:c,builder:(d)=>AlertDialog(title:const Text('Clear browsing data?'),content:const Text('This removes local history, cached files and website cookies. Bookmarks and notes are kept.'),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Clear data'))]));if(ok==true)await widget.onClear();}),
  ListTile(leading:const Icon(Icons.privacy_tip_outlined),title:const Text('Privacy policy'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const PolicyPage(privacy:true)))),
  ListTile(leading:const Icon(Icons.description_outlined),title:const Text('Terms of use'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const PolicyPage(privacy:false)))),
 ]));
}
class ThemeStorePage extends StatefulWidget{
 const ThemeStorePage({super.key,required this.p,required this.onSave});
 final P p;final Future<void> Function(P) onSave;
 @override State<ThemeStorePage> createState()=>_ThemeStoreState();
}
class _ThemeStoreState extends State<ThemeStorePage>{
 bool loading=true;String? error;List<Map<String,dynamic>> themes=[];late P current;
 @override void initState(){super.initState();current=widget.p.copy();load();}
 Future<void> load()async{setState(()=>loading=true);try{final rows=await lightSupabase.from('light_themes').select('id,user_id,name,description,theme,created_at').order('created_at',ascending:false).limit(60);themes=(rows as List).map((e)=>Map<String,dynamic>.from(e as Map)).toList();error=null;}catch(e){error='Could not load the theme store. Check your connection and try again.';}if(mounted)setState(()=>loading=false);}
 Future<void> publish()async{
  final user=lightSupabase.auth.currentUser;if(user==null){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Sign in to publish a theme.')));return;}
  final name=TextEditingController(),description=TextEditingController();
  final ok=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(title:const Text('Publish your theme'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:name,maxLength:32,decoration:const InputDecoration(labelText:'Theme name')),TextField(controller:description,maxLength:160,decoration:const InputDecoration(labelText:'Description'))]),actions:[TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Publish free'))]));
  if(ok!=true){name.dispose();description.dispose();return;}
  final title=name.text.trim();if(title.length<2){name.dispose();description.dispose();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Theme name must be at least 2 characters.')));return;}
  final p=current;
  final theme={'accent':p.accent,'background':p.background,'surface':p.surface,'glass':p.glass,'glassColor':p.glassColor,'glassOpacity':p.glassOpacity,'glassBlur':p.glassBlur,'font':p.font,'wallpaper':p.wallpaper,'live':false,'desktop':p.desktop,'widgets':p.widgets,'customWidgets':p.customWidgets};
  try{await lightSupabase.from('light_themes').insert({'user_id':user.id,'name':title,'description':description.text.trim(),'theme':theme});if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Theme published to the free community store.')));await load();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not publish. Sign in and check your connection.')));}
  name.dispose();description.dispose();
 }
 Future<void> applyTheme(Map<String,dynamic> row)async{
  final raw=row['theme'];if(raw is! Map)return;final data=Map<String,dynamic>.from(raw);final n=current.copy();
  int color(String k,int old)=>data[k] is num?(data[k] as num).toInt():old;
  n.accent=color('accent',n.accent);n.background=color('background',n.background);n.surface=color('surface',n.surface);n.glassColor=color('glassColor',n.glassColor);
  if(data['glass'] is bool)n.glass=data['glass'];if(data['glassOpacity'] is num)n.glassOpacity=(data['glassOpacity'] as num).toDouble().clamp(.04,.55).toDouble();if(data['glassBlur'] is num)n.glassBlur=(data['glassBlur'] as num).toDouble().clamp(0,32).toDouble();
  if(['Roboto','serif','monospace'].contains(data['font']))n.font=data['font'];
  const walls=['Aurora','Dusk','Deep ocean','Mono','Dream','Nebula','Glass tide','Solar','Nocturne','Afterglow'];if(walls.contains(data['wallpaper']))n.wallpaper=data['wallpaper'];
  if(data['widgets'] is List)n.widgets=(data['widgets'] as List).whereType<String>().where((x)=>['Clock','Search','Bookmarks','History','Downloads','Extensions','Notes','Themes','Settings'].contains(x)).toSet().toList();
  await widget.onSave(n);if(mounted){setState(()=>current=n);ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('${row['name']} applied.')));}
 }
 Future<void> removeTheme(Map<String,dynamic> row)async{try{await lightSupabase.from('light_themes').delete().eq('id',row['id']);await load();}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Could not remove this theme.')));}}
 @override Widget build(BuildContext c){final uid=lightSupabase.auth.currentUser?.id;return Scaffold(appBar:AppBar(title:const Text('LIGHT Theme Store'),actions:[IconButton(onPressed:load,icon:const Icon(Icons.refresh))]),floatingActionButton:FloatingActionButton.extended(onPressed:publish,icon:const Icon(Icons.cloud_upload_outlined),label:const Text('Publish theme')),body:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error!),TextButton(onPressed:load,child:const Text('Retry'))])):themes.isEmpty?const Center(child:Text('No community themes yet. Be the first to publish one.')):ListView.builder(padding:const EdgeInsets.fromLTRB(16,16,16,90),itemCount:themes.length,itemBuilder:(c,i){final row=themes[i];final data=row['theme'] is Map?Map<String,dynamic>.from(row['theme'] as Map):<String,dynamic>{};final accent=data['accent'] is num?Color((data['accent'] as num).toInt()):Colors.blueGrey;return Card(child:ListTile(leading:CircleAvatar(backgroundColor:accent,child:const Icon(Icons.palette_outlined,color:Colors.white)),title:Text((row['name']??'Untitled').toString()),subtitle:Text((row['description']??'Community theme').toString(),maxLines:2,overflow:TextOverflow.ellipsis),onTap:()=>applyTheme(row),trailing:uid!=null&&row['user_id']==uid?IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>removeTheme(row)):const Icon(Icons.download_outlined)));}));}
}
class MusicPlayer extends StatefulWidget{
 const MusicPlayer({super.key,this.onTrackChanged,this.onClose});
 final ValueChanged<String>? onTrackChanged;final VoidCallback? onClose;
 @override State<MusicPlayer> createState()=>_MusicPlayerState();
}
class _MusicPlayerState extends State<MusicPlayer>{
 String lastTitle='YouTube Music';
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('YouTube Music'),leading:IconButton(icon:const Icon(Icons.arrow_back),onPressed:onClose??()=>Navigator.maybePop(c))),body:InAppWebView(initialUrlRequest:URLRequest(url:WebUri('https://music.youtube.com/')),initialSettings:InAppWebViewSettings(javaScriptEnabled:true,domStorageEnabled:true,thirdPartyCookiesEnabled:true,mediaPlaybackRequiresUserGesture:false,useWideViewPort:true,loadWithOverviewMode:true,allowsInlineMediaPlayback:true),onTitleChanged:(controller,title){final value=(title??'').trim();if(value.isNotEmpty&&value!=lastTitle){lastTitle=value;widget.onTrackChanged?.call(value);}}));
}

class SavedDownloads extends StatefulWidget{
 const SavedDownloads({super.key,required this.items,required this.onOpen,required this.onRemove});
 final List<Map<String,String>> items;final ValueChanged<Map<String,String>> onOpen;final Future<void> Function(Map<String,String>) onRemove;
 @override State<SavedDownloads> createState()=>_SavedDownloadsState();
}
class _SavedDownloadsState extends State<SavedDownloads>{
 late List<Map<String,String>> items;
 bool refreshing=false;
 @override void initState(){super.initState();items=widget.items.map((e)=>Map<String,String>.from(e)).toList();refreshStatuses();}
 Future<void> refreshStatuses()async{
  if(refreshing)return;
  refreshing=true;
  for(final item in items){
   final id=int.tryParse(item['id']??'');
   if(id==null)continue;
   try{
    final data=await const MethodChannel('light/download').invokeMapMethod<String,dynamic>('status',{'id':id});
    if(data!=null){
     item['status']=(data['status']??'Unknown').toString();
     item['downloaded']=(data['downloaded']??0).toString();
     item['total']=(data['total']??-1).toString();
     item['reason']=(data['reason']??0).toString();
    }
   }catch(_){item['status']='Status unavailable';}
  }
  refreshing=false;
  if(mounted)setState((){});
 }
 String sizeLabel(String raw){final n=int.tryParse(raw)??0;if(n<1024)return '$n B';if(n<1048576)return '${(n/1024).toStringAsFixed(1)} KB';return '${(n/1048576).toStringAsFixed(1)} MB';}
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Downloads'),actions:[IconButton(onPressed:refreshStatuses,tooltip:'Refresh download status',icon:const Icon(Icons.refresh))]),body:items.isEmpty?const Center(child:Text('No downloads yet.')):ListView.builder(itemCount:items.length,itemBuilder:(c,i){final item=items[i];final status=item['status']??'Tap refresh for status';final downloaded=int.tryParse(item['downloaded']??'0')??0;final total=int.tryParse(item['total']??'-1')??-1;final progress=total>0?(downloaded/total).clamp(0.0,1.0):null;return ListTile(leading:Icon(status=='Completed'?Icons.download_done_outlined:status=='Failed'?Icons.error_outline:Icons.downloading),title:Text(item['name']??'Download',maxLines:1,overflow:TextOverflow.ellipsis),subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(status+(total>0?' • ${sizeLabel(item['downloaded']??'0')} / ${sizeLabel(item['total']??'0')}':''),maxLines:2,overflow:TextOverflow.ellipsis),if(progress!=null)Padding(padding:const EdgeInsets.only(top:5),child:LinearProgressIndicator(value:progress,minHeight:3)),if(status=='Failed')Text('Android download error code: ${item['reason']??'unknown'}',style:Theme.of(c).textTheme.bodySmall)]),isThreeLine:progress!=null||status=='Failed',onTap:()=>widget.onOpen(item),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await widget.onRemove(item);if(mounted)setState(()=>items.removeWhere((e)=>e['id']==item['id']));}));}));
}
class PolicyPage extends StatelessWidget{
 const PolicyPage({super.key,required this.privacy});final bool privacy;
 @override Widget build(BuildContext c){
 final title=privacy?'Privacy policy':'Terms of use';
 final paragraphs=privacy?[
 'LIGHT stores preferences, bookmarks, browsing history, notes and download records locally on this device.',
 'When you visit a website, that website receives the connection and browser information needed to serve its pages. Third-party websites have their own privacy practices.',
 'LIGHT does not currently provide its own search index. Search queries currently use a clearly labelled Google fallback. If you sign in and choose cloud backup, LIGHT uploads bookmarks, appearance settings and homepage widgets to Supabase under your account. History, downloads and imported scripts are not included.',
 'Browsing history, downloads and notes remain local and are not included in cloud sync. Clearing browsing data removes local history, cached files and website cookies. Bookmarks remain local unless you choose to back them up. If you publish a theme to the community store, its name, description and appearance settings are made publicly viewable to other LIGHT users.',
 'Imported JavaScript content scripts run in the context of the website domain you approve. They may read or change that page. Only install scripts you trust.',
 'This policy describes the current development build and must be reviewed before a public production release. No support contact has been published yet.'
 ]:[
 'You are responsible for how you use LIGHT and for following applicable laws and the terms of websites you visit.',
 'Websites and online services displayed in LIGHT are operated by third parties. Their content, availability and privacy practices are not controlled by LIGHT.',
 'Imported JavaScript scripts can interact with pages on their approved domain. Only install code from sources you trust.',
 'LIGHT is provided as-is during development. Website compatibility, downloads and performance may vary by device and Android WebView version. Optional cloud backup stores bookmarks and appearance settings in your authenticated account. Themes you publish are public community content. Only publish themes and descriptions you have the right to share; do not include personal information. The embedded BitChord music player is a third-party service and is subject to its own terms and privacy practices.',
 'These terms are a product information draft, not a substitute for jurisdiction-specific legal review. Add operator identity and a support contact before public distribution.'
 ];
 return Scaffold(appBar:AppBar(title:Text(title)),body:ListView(padding:const EdgeInsets.all(20),children:[Text('LIGHT BROWSER',style:TextStyle(color:Theme.of(c).colorScheme.primary,letterSpacing:2,fontWeight:FontWeight.bold)),const SizedBox(height:16),Text(title,style:Theme.of(c).textTheme.headlineMedium),const SizedBox(height:16),for(final p in paragraphs)Padding(padding:const EdgeInsets.only(bottom:16),child:Text(p,style:const TextStyle(height:1.55))) ]));
 }
}
class SavedPages extends StatefulWidget{const SavedPages({super.key,required this.title,required this.items,required this.onOpen,required this.onRemove,this.onClear});final String title;final List<Map<String,String>> items;final ValueChanged<String> onOpen;final Future<void> Function(Map<String,String>) onRemove;final Future<void> Function()? onClear;@override State<SavedPages> createState()=>_SavedPagesState();}
class _SavedPagesState extends State<SavedPages>{late List<Map<String,String>> items;@override void initState(){super.initState();items=widget.items.map((e)=>Map<String,String>.from(e)).toList();}Future<void> remove(Map<String,String> item)async{await widget.onRemove(item);if(mounted)setState(()=>items.removeWhere((e)=>e['url']==item['url']));}Future<void> clear()async{await widget.onClear?.call();if(mounted)setState(items.clear);}@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(widget.title),actions:[if(widget.onClear!=null)IconButton(onPressed:clear,tooltip:'Clear history',icon:const Icon(Icons.delete_sweep_outlined))]),body:items.isEmpty?Center(child:Text('No ${widget.title.toLowerCase()} saved yet.')):ListView.builder(itemCount:items.length,itemBuilder:(c,i){final item=items[i];final url=item['url']??'';return ListTile(leading:Icon(widget.title=='History'?Icons.history:Icons.bookmark_outline),title:Text(item['title']??url,maxLines:1,overflow:TextOverflow.ellipsis),subtitle:Text(url,maxLines:1,overflow:TextOverflow.ellipsis),onTap:()=>widget.onOpen(url),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>remove(item)));}));}
class Notes extends StatefulWidget{const Notes({super.key});@override State<Notes> createState()=>_NotesState();}
class _NotesState extends State<Notes>{final t=TextEditingController();@override void initState(){super.initState();SharedPreferences.getInstance().then((p)=>t.text=p.getString('notes')??'');}@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('Notes'),actions:[IconButton(onPressed:()async{final p=await SharedPreferences.getInstance();await p.setString('notes',t.text);},icon:const Icon(Icons.save))]),body:Padding(padding:const EdgeInsets.all(16),child:TextField(controller:t,maxLines:null,expands:true,decoration:const InputDecoration(hintText:'Write a note…',border:InputBorder.none))));}
class Info extends StatelessWidget{const Info(this.title,this.body,{super.key});final String title,body;@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(title)),body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Text(body,textAlign:TextAlign.center))));}
