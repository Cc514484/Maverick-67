package mikolka.vslice.ui.mainmenu;

import mikolka.vslice.freeplay.FreeplayState;
import options.OptionsState;
import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.effects.FlxFlicker;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import mikolka.vslice.ui.title.TitleState; 
import flixel.util.FlxColor;
import flixel.text.FlxText;
import flixel.FlxObject; 
import flixel.addons.display.FlxBackdrop;
import flixel.addons.display.FlxGridOverlay;
import flixel.addons.transition.FlxTransitionableState;

#if !LEGACY_PSYCH
#if MODS_ALLOWED
import states.ModsMenuState;
#end
import states.AchievementsMenuState;
import states.CreditsState;
import states.editors.MasterEditorMenu;
#else
import editors.MasterEditorMenu;
#end

import mikolka.compatibility.VsliceOptions;

@:access(mikolka.vslice.ui.MainMenuState)
class DesktopMenuState extends FlxBasic
{
	var optionShit:Array<String> = [
		'story_mode',
		'freeplay',
		'credits',
		'options'
	];
	
	var sideImageNames:Array<String> = ['me1', 'me2', 'me3', 'me4'];
	public static var curSelected:Int = 0; 
	var selectedSomethin:Bool = false;
	var menuItems:FlxTypedGroup<FlxSprite>;
	var camFollow:FlxObject; 
	
	var sideImage:FlxSprite; 
	var leftImage:FlxSprite;
	var gridBG:FlxBackdrop;
	var sideImageTween:FlxTween;
	var itemTweens:Array<FlxTween> = []; 
	
	var host:MainMenuState;

	public function new(host:MainMenuState) {
		super();
		this.host = host;
		host.add(this);

		host.bg.scrollFactor.set(0, 0);
		host.bg.updateHitbox();
		host.bg.screenCenter();

		host.magenta.scrollFactor.set(0, 0);
		host.magenta.updateHitbox();
		host.magenta.screenCenter();

		// พื้นหลังตาราง Grid
		gridBG = new FlxBackdrop(FlxGridOverlay.createGrid(80, 80, 160, 160, true, 0xFFFFCC80, 0xFFFFF9C4));
		gridBG.velocity.set(20, 20);
		gridBG.scrollFactor.set(0.1, 0.1);
		gridBG.alpha = 0.6;
		FlxTween.tween(gridBG, {alpha: 1}, 0.5, {ease: FlxEase.quadOut});
		host.add(gridBG);

		camFollow = new FlxObject(0, 0, 1, 1);
		host.add(camFollow);

		var scr:Float = (optionShit.length - 4) * 0.135;
		if (optionShit.length < 6) scr = 0;

		leftImage = new FlxSprite(-800, 0);
		leftImage.loadGraphic(Paths.image('Menu/ihatewin11', 'shared'));
		leftImage.antialiasing = VsliceOptions.ANTIALIASING;
		leftImage.scrollFactor.set(0, scr);
		leftImage.screenCenter(Y);
		host.add(leftImage);
		FlxTween.tween(leftImage, {x: 0}, 2.0, {ease: FlxEase.expoOut});

		sideImage = new FlxSprite(FlxG.width, 0);
		sideImage.antialiasing = VsliceOptions.ANTIALIASING;
		sideImage.scrollFactor.set(0, scr);
		host.add(sideImage);

		menuItems = new FlxTypedGroup<FlxSprite>();
		host.add(menuItems);

		for (i in 0...optionShit.length)
		{
			var offset:Float = 108 - (Math.max(optionShit.length, 4) - 4) * 80;
			var menuItem:FlxSprite = new FlxSprite(-500, (i * 150) + offset);
			menuItem.antialiasing = VsliceOptions.ANTIALIASING;
			menuItem.frames = Paths.getSparrowAtlas('mainmenu/menu_' + optionShit[i]);
			menuItem.animation.addByPrefix('idle', optionShit[i] + " basic", 24);
			menuItem.animation.addByPrefix('selected', optionShit[i] + " white", 24);
			menuItem.animation.play('idle');
			menuItem.ID = i;
			menuItems.add(menuItem);
			menuItem.scrollFactor.set(0, scr);
			menuItem.updateHitbox();
			itemTweens.push(null);
			FlxTween.tween(menuItem, {x: 100}, 1 + (i * 0.15), {ease: FlxEase.expoOut, startDelay: 0.1});
		} 

		// ส่วนแสดงผล Version Text
		var fnfVer:FlxText = new FlxText(-500, FlxG.height - 18, FlxG.width, 'v${MainMenuState.funkinVersion} (P-slice ${MainMenuState.pSliceVersion})', 12);
		var mowVer:FlxText = new FlxText(-500, 700 - 18, FlxG.width, "Mow Engine " + MainMenuState.MowVersion, 12);
		var psychVer:FlxText = new FlxText(FlxG.width + 500, FlxG.height - 18, FlxG.width, "Psych Engine " + MainMenuState.psychEngineVersion, 12);
		var crazyVer:FlxText = new FlxText(FlxG.width + 500, 700 - 18, FlxG.width, "vs. Flame hero " + MainMenuState.crazyVersion, 12);
		
		psychVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, RIGHT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		mowVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		crazyVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, RIGHT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		fnfVer.setFormat(Paths.font("vcr.ttf"), 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);

		psychVer.scrollFactor.set();
		fnfVer.scrollFactor.set();
		mowVer.scrollFactor.set();
		crazyVer.scrollFactor.set();

		host.add(psychVer);
		host.add(fnfVer);
		host.add(mowVer);
		host.add(crazyVer);

		FlxTween.tween(fnfVer, {x: 0}, 1.2, {ease: FlxEase.expoOut, startDelay: 0.1});
		FlxTween.tween(mowVer, {x: 0}, 1.2, {ease: FlxEase.expoOut, startDelay: 0.2});
		FlxTween.tween(psychVer, {x: 0}, 1.2, {ease: FlxEase.expoOut, startDelay: 0.1});
		FlxTween.tween(crazyVer, {x: 0}, 1.2, {ease: FlxEase.expoOut, startDelay: 0.2});

		FlxG.camera.follow(camFollow, null, 0.06);
		changeItem();
	}

	override function update(elapsed:Float)
	{
		if (!selectedSomethin)
		{
			if (host.controls.UI_UP_P) changeItem(-1);
			if (host.controls.UI_DOWN_P) changeItem(1);

			if (host.controls.BACK)
			{
				selectedSomethin = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new TitleState());
			}

			if (host.controls.ACCEPT)
			{
				selectedSomethin = true;
				FlxG.sound.play(Paths.sound('confirmMenu'));
				
				var choice:String = optionShit[curSelected];

				// ระบบซูมกล้องและ Fade หน้าจอ
				if (choice != 'freeplay')
				{
					FlxTween.tween(FlxG.camera, {zoom: 1.15}, 1.1, {ease: FlxEase.quadInOut});
					FlxG.camera.fade(FlxColor.BLACK, 0.8, false);
				}

				if (VsliceOptions.FLASHBANG)
					FlxFlicker.flicker(host.magenta, 1.1, 0.15, false);

				// เลื่อนปุ่มอื่นที่ไม่ถูกเลือกออกทางซ้าย
				for (i in 0...menuItems.members.length)
				{
					if (i == curSelected) continue;
					FlxTween.tween(menuItems.members[i], {alpha: 0, x: -500}, 0.5, {
						ease: FlxEase.expoIn,
						onComplete: function(twn:FlxTween) { menuItems.members[i].kill(); }
					});
				} 

				FlxFlicker.flicker(menuItems.members[curSelected], 1, 0.06, false, false, function(flick:FlxFlicker)
				{
					switch (choice)
					{
						case 'story_mode': MusicBeatState.switchState(new StoryMenuState());
						case 'freeplay':
							{
								host.persistentDraw = true;
								host.persistentUpdate = false;
								host.openSubState(new FreeplayState());
								host.subStateOpened.addOnce(state -> {
									// ระบบคืนค่าปุ่มเมื่อกลับมาจาก Freeplay
									selectedSomethin = false;
									for (item in menuItems.members) {
										item.revive();
										item.visible = true;
										item.alpha = 1;
										item.x = 100; // กลับไปตำแหน่ง X เริ่มต้น
										if (itemTweens[item.ID] != null) itemTweens[item.ID].cancel();
									}
									changeItem(0);
								});
							}
						case 'credits': MusicBeatState.switchState(new CreditsState());
						case 'options': host.goToOptions();
					}
				});
			}
			
			if (host.controls.justPressed('debug_1'))
			{
				selectedSomethin = true;
				MusicBeatState.switchState(new MasterEditorMenu());
			}
		}
		super.update(elapsed);
	}

	function changeItem(huh:Int = 0)
	{
		if (huh != 0) FlxG.sound.play(Paths.sound('scrollMenu'));

		// เคลียร์ค่าปุ่มเก่า
		if (itemTweens[curSelected] != null) itemTweens[curSelected].cancel();
		menuItems.members[curSelected].animation.play('idle');
		menuItems.members[curSelected].updateHitbox();
		itemTweens[curSelected] = FlxTween.tween(menuItems.members[curSelected], {x: 100}, 0.15, {ease: FlxEase.quadOut});

		curSelected += huh;
		if (curSelected >= menuItems.length) curSelected = 0;
		if (curSelected < 0) curSelected = menuItems.length - 1;

		// ตั้งค่าปุ่มใหม่ที่เลือก
		var targetItem = menuItems.members[curSelected];
		targetItem.animation.play('selected');
		targetItem.centerOffsets();
		if (itemTweens[curSelected] != null) itemTweens[curSelected].cancel();
		itemTweens[curSelected] = FlxTween.tween(targetItem, {x: 140}, 0.2, {ease: FlxEase.quadOut});

		// อัปเดตรูปภาพด้านข้าง
		if (sideImageTween != null) sideImageTween.cancel();
		sideImage.loadGraphic(Paths.image('Menu/' + sideImageNames[curSelected], 'shared'));
		sideImage.alpha = 0;
		sideImage.x = FlxG.width;
		sideImage.screenCenter(Y);
		sideImageTween = FlxTween.tween(sideImage, {x: FlxG.width - sideImage.width - 20, alpha: 1}, 0.5, {ease: FlxEase.backOut});
		
		camFollow.setPosition(targetItem.getGraphicMidpoint().x, targetItem.getGraphicMidpoint().y);
	}
}