# Copyright (C) 2026 Lubos Dolezel
#
# Build of Apple's Chess for Darling (Apple's sources are under the Apple Sample Code License, the sjeng engine
# under the GPL; both licences ship in the app bundle).
project(Chess)

# The sources use the modern Objective-C runtime and Metal, which the 32-bit slices do not have
if (NOT BUILD_TARGET_64BIT)
	return()
endif ()

find_package(FLEX REQUIRED)

# --- The engine: sjeng, run by the application as Contents/Resources/sjeng.ChessEngine ---

add_darling_executable(sjeng.ChessEngine
	sjeng/attacks.c sjeng/crazy.c sjeng/epd.c sjeng/learn.c sjeng/partner.c sjeng/seval.c
	sjeng/ttable.c sjeng/book.c sjeng/ecache.c sjeng/eval.c sjeng/moves.c sjeng/search.c
	sjeng/sjeng.c sjeng/utils.c sjeng/newbook.c sjeng/proof.c sjeng/neval.c sjeng/rcfile.c
	sjeng/leval.c sjeng/draw.c sjeng/see.c sjeng/segtb.c
)
target_compile_options(sjeng.ChessEngine PRIVATE -nostdinc -fcommon -w)
target_link_libraries(sjeng.ChessEngine system)

# --- The application ---

# MBCEngineCommands.l is the scanner for the engine's output; Xcode runs lex with -R (reentrant)
flex_target(MBCEngineCommands Sources/MBCEngineCommands.l ${CMAKE_CURRENT_BINARY_DIR}/MBCEngineCommands.c
	COMPILE_FLAGS "-R")

# Apple implements SharePlay in Swift on top of GroupActivities, which Darling lacks: darling/ has the Objective-C
# interface of that code (Chess-Swift.h, which Xcode generates) and an implementation that never joins a session.
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/darling ${CMAKE_CURRENT_SOURCE_DIR}/Sources)

add_compile_definitions(DARLING_METAL_ANY_GPU=1)
add_compile_options(
	-nostdinc
	-Wno-deprecated-declarations
	-fobjc-weak
	-Wno-c++11-narrowing
)

add_darling_executable(Chess
	Sources/main.mm
	Sources/MBCAbout.mm
	Sources/MBCAnimation.mm
	Sources/MBCBoard.mm
	Sources/MBCBoardAnimation.mm
	Sources/MBCBoardCommon.mm
	Sources/MBCBoardMTLView.mm
	Sources/MBCBoardMTLViewAccessibility.mm
	Sources/MBCBoardMTLViewDraw.mm
	Sources/MBCBoardMTLViewMouse.mm
	Sources/MBCBoardView.mm
	Sources/MBCBoardViewAccessibility.mm
	Sources/MBCBoardViewDraw.mm
	Sources/MBCBoardViewModels.mm
	Sources/MBCBoardViewMouse.mm
	Sources/MBCBoardViewTextures.mm
	Sources/MBCBoardWin.mm
	Sources/MBCController.mm
	Sources/MBCDebug.cp
	Sources/MBCDocument.mm
	Sources/MBCDrawStyle.m
	Sources/MBCEngine.mm
	${FLEX_MBCEngineCommands_OUTPUTS}
	Sources/MBCFloatingBoardWindow.mm
	Sources/MBCGameInfo.mm
	Sources/MBCInteractivePlayer.mm
	Sources/MBCMathUtilities.m
	Sources/MBCMeshLoader.mm
	Sources/MBCMetalCamera.mm
	Sources/MBCMetalMaterials.mm
	Sources/MBCMetalRenderer.mm
	Sources/MBCMoveAnimation.mm
	Sources/MBCMoveGenerator.mm
	Sources/MBCMoveTableView.mm
	Sources/MBCMoveTableViewAccessibility.mm
	Sources/MBCPlayer.mm
	Sources/MBCRecordingController.mm
	Sources/MBCRemotePlayer.mm
	Sources/MBCRenderable.mm
	Sources/MBCStretchyTextCell.mm
	Sources/MBCUserDefaults.mm
	darling/DarlingSharePlay.m
)
# Apple's Xcode project compiles these files with automatic reference counting and the rest of the application without it
foreach (arc_source
	MBCBoardMTLView.mm MBCBoardMTLViewAccessibility.mm MBCBoardMTLViewDraw.mm MBCBoardMTLViewMouse.mm MBCDrawStyle.m
	MBCMeshLoader.mm MBCMetalCamera.mm MBCMetalMaterials.mm MBCMetalRenderer.mm MBCRecordingController.mm MBCRenderable.mm
	MBCUserDefaults.mm)
	set_source_files_properties(Sources/${arc_source} PROPERTIES COMPILE_OPTIONS -fobjc-arc)
endforeach ()
set_source_files_properties(${FLEX_MBCEngineCommands_OUTPUTS} PROPERTIES LANGUAGE C)
set_source_files_properties(Sources/MBCDebug.cp PROPERTIES LANGUAGE CXX)

target_link_libraries(Chess AppKit Foundation objc OpenGL Metal MetalKit MetalPerformanceShaders ModelIO GameKit UserNotifications ScreenCaptureKit SystemConfiguration CoreFoundation UniformTypeIdentifiers CoreMedia QuartzCore cxx clang_rt_osx)

set(Chess_contents "libexec/darling/Applications/Chess.app/Contents")

# --- The bundle ---

# Info.plist: fill in the build settings Xcode would substitute, and name the icon (Xcode takes it from the
# asset catalog; Darling has no actool, so the catalog's PNGs are made into AppIcon.icns below)
set(Chess_marketing_version "3.18")
set(Chess_source_version "570.1")
file(READ Resources/MBChess-Info.plist Chess_plist)
string(REPLACE "$(MARKETING_VERSION)" "${Chess_marketing_version}" Chess_plist "${Chess_plist}")
string(REPLACE "$(CURRENT_PROJECT_VERSION)" "${Chess_marketing_version}" Chess_plist "${Chess_plist}")
string(REPLACE "$(RC_ProjectSourceVersion)" "${Chess_source_version}" Chess_plist "${Chess_plist}")
string(REPLACE "\t<key>CFBundleExecutable</key>" "\t<key>CFBundleIconFile</key>\n\t<string>AppIcon</string>\n\t<key>CFBundleExecutable</key>"
	Chess_plist "${Chess_plist}")
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/Info.plist "${Chess_plist}")
file(WRITE ${CMAKE_CURRENT_BINARY_DIR}/PkgInfo "APPL????")
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS Resources/MBChess-Info.plist)

# The icon: each appiconset image is named like the images of an .iconset
file(GLOB Chess_icon_images ${CMAKE_CURRENT_SOURCE_DIR}/MBChess/Images.xcassets/AppIcon.appiconset/*.png)
add_custom_command(OUTPUT ${CMAKE_CURRENT_BINARY_DIR}/AppIcon.icns
	COMMAND $<TARGET_FILE:iconset2icns> ${CMAKE_CURRENT_SOURCE_DIR}/MBChess/Images.xcassets/AppIcon.appiconset
		${CMAKE_CURRENT_BINARY_DIR}/AppIcon.icns
	DEPENDS ${Chess_icon_images}
	COMMENT "Creating AppIcon.icns")
add_custom_target(Chess_icons ALL DEPENDS ${CMAKE_CURRENT_BINARY_DIR}/AppIcon.icns)
add_dependencies(Chess_icons iconset2icns)

install(TARGETS Chess DESTINATION ${Chess_contents}/MacOS)
install(FILES
		${CMAKE_CURRENT_BINARY_DIR}/Info.plist
		${CMAKE_CURRENT_BINARY_DIR}/PkgInfo
	DESTINATION ${Chess_contents})
install(TARGETS sjeng.ChessEngine DESTINATION ${Chess_contents}/Resources)

# Resources. Xcode copies the files of the groups into the top of Resources, and in the textures it keeps only the
# highest resolution: the @2x file takes the place of the plain one.
install(FILES
		${CMAKE_CURRENT_BINARY_DIR}/AppIcon.icns
		Resources/Chess.txt
		Resources/Defaults.plist
		Resources/SpeechHelp.plist
		Resources/container-migration.plist
		Resources/background.pdf
		Resources/irradiance.png
		Sources/MBCShaders.metal
		Sources/MBCShadersArrow.metal
		Sources/MBCShadersDecal.metal
		Sources/MBCShadersGround.metal
		Sources/MBCShaderTypes.h
		Resources/Icons/Chess_128x128.png
		sjeng/sjeng.rc
		sjeng/COPYING
		sjeng/books/bug.opn
		sjeng/books/losers.opn
		sjeng/books/suicide.opn
		prebuilt/books/nbook.db
		prebuilt/books/zbook.db
	DESTINATION ${Chess_contents}/Resources)

file(GLOB Chess_mtl_resources
	${CMAKE_CURRENT_SOURCE_DIR}/Resources/MTL/*/*.jpg
	${CMAKE_CURRENT_SOURCE_DIR}/Resources/MTL/*/*.png)
install(FILES ${Chess_mtl_resources} DESTINATION ${Chess_contents}/Resources)
install(FILES
		Textures/selected_piece_texture.png
	DESTINATION ${Chess_contents}/Resources)
install(FILES Textures/selected_piece_texture@2x.png
	DESTINATION ${Chess_contents}/Resources RENAME selected_piece_texture.png)

install(DIRECTORY Resources/Meshes DESTINATION ${Chess_contents}/Resources)

# The styles: the @2x image replaces the plain one
file(GLOB Chess_styles RELATIVE ${CMAKE_CURRENT_SOURCE_DIR}/Styles ${CMAKE_CURRENT_SOURCE_DIR}/Styles/*)
foreach(style IN LISTS Chess_styles)
	file(GLOB Chess_style_files ${CMAKE_CURRENT_SOURCE_DIR}/Styles/${style}/*)
	foreach(file IN LISTS Chess_style_files)
		get_filename_component(name ${file} NAME)
		if (name MATCHES "@2x\\.png$")
			string(REPLACE "@2x.png" ".png" plain ${name})
			install(FILES ${file} DESTINATION ${Chess_contents}/Resources/Styles/${style} RENAME ${plain})
		else ()
			string(REPLACE ".png" "@2x.png" retina ${name})
			if (NOT EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/Styles/${style}/${retina} OR NOT name MATCHES "\\.png$")
				install(FILES ${file} DESTINATION ${Chess_contents}/Resources/Styles/${style})
			endif ()
		endif ()
	endforeach()
endforeach()

# Localization: the strings, and the nibs compiled from the .xib files (tools/compile-nibs.sh; Darling has no
# ibtool)
install(DIRECTORY en.lproj DESTINATION ${Chess_contents}/Resources
	PATTERN "ChessTuner-InfoPlist.strings" EXCLUDE)
install(DIRECTORY prebuilt-nibs/Base.lproj DESTINATION ${Chess_contents}/Resources)
