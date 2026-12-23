# ioquake3-PS3 Makefile, needs PS3DEV (and PSL1GHT, default PS3DEV). make [pkg|self|install|clean|all-flavors];
# flavor: ta/oa/classic/ef/dc or TA=1 OA=1 CLASSIC=1 EF=1 DC=1, DEBUG=1 for logs; dirs build/ build_{ta,oa,qc,ef,dc}/

ifeq ($(strip $(PS3DEV)),)
  $(error "Set PS3DEV in your environment. export PS3DEV=/usr/local/ps3dev")
endif
ifeq ($(strip $(PSL1GHT)),)
  PSL1GHT := $(PS3DEV)
endif

#--- Flavor selection (q3 is default; `make ta` / `make oa` set TA/OA=1) ----------

include flavors.mk

CONTENT_ID := UP0001-$(TITLE_ID)_00-0000000000000000
PORTDIR    := $(CURDIR)

ifneq ($(wildcard $(PORTDIR)/icons/$(ICON0_SUBDIR)/ICON0.PNG),)
  ICON0 ?= $(PORTDIR)/icons/$(ICON0_SUBDIR)/ICON0.PNG
else ifneq ($(wildcard $(PORTDIR)/ICON0.PNG),)
  ICON0 ?= $(PORTDIR)/ICON0.PNG
else
  ICON0 ?= $(PS3DEV)/bin/ICON0.PNG
endif

#--- Toolchain --------------------------------------------------------------------
PREFIX  := $(PS3DEV)/ppu/bin/ppu-
CC      := $(PREFIX)gcc
CXX     := $(PREFIX)g++
LD      := $(PREFIX)gcc
AR      := $(PREFIX)ar
OBJCOPY := $(PREFIX)objcopy
STRIP   := $(PREFIX)strip
SPRXLINK := $(PS3DEV)/bin/sprxlinker
FSELF    := $(PS3DEV)/bin/fself
MAKE_SELF_NPDRM := $(PS3DEV)/bin/make_self_npdrm


#--- PSL1GHT SDK paths ------------------------------------------------------------
PSL1GHT_INC  := $(PSL1GHT)/ppu/include
PSL1GHT_LIB  := $(PSL1GHT)/ppu/lib
PORTLIBS_INC  := $(PS3DEV)/portlibs/ppu/include
PORTLIBS_LIB  := $(PS3DEV)/portlibs/ppu/lib

#--- ioq3 sources (same for all three flavors) ------------------------------------
IOQ3_SRCS := \
  code/qcommon/cmd.c \
  code/qcommon/cm_load.c \
  code/qcommon/cm_patch.c \
  code/qcommon/cm_polylib.c \
  code/qcommon/cm_test.c \
  code/qcommon/cm_trace.c \
  code/qcommon/common.c \
  code/qcommon/cvar.c \
  code/qcommon/files.c \
  code/qcommon/huffman.c \
  code/qcommon/md4.c \
  code/qcommon/md5.c \
  code/qcommon/msg.c \
  code/qcommon/net_chan.c \
  code/qcommon/net_ip.c \
  code/qcommon/q_math.c \
  code/qcommon/q_shared.c \
  code/qcommon/unzip.c \
  code/qcommon/vm.c \
  code/qcommon/vm_interpreted.c \
  code/client/cl_cgame.c \
  code/client/cl_cin.c \
  code/client/cl_console.c \
  code/client/cl_input.c \
  code/client/cl_keys.c \
  code/client/cl_main.c \
  code/client/cl_net_chan.c \
  code/client/cl_parse.c \
  code/client/cl_scrn.c \
  code/client/cl_ui.c \
  code/client/snd_dma.c \
  code/client/snd_mem.c \
  code/client/snd_mix.c \
  code/client/snd_codec.c \
  code/client/snd_codec_wav.c \
  code/client/snd_codec_ogg.c \
  code/client/snd_codec_mp3.c \
  code/client/snd_adpcm.c \
  code/client/snd_wavelet.c \
  code/server/sv_bot.c \
  code/server/sv_ccmds.c \
  code/server/sv_client.c \
  code/server/sv_game.c \
  code/server/sv_init.c \
  code/server/sv_main.c \
  code/server/sv_net_chan.c \
  code/server/sv_snapshot.c \
  code/server/sv_world.c \
  code/botlib/be_aas_bspq3.c \
  code/botlib/be_aas_cluster.c \
  code/botlib/be_aas_debug.c \
  code/botlib/be_aas_entity.c \
  code/botlib/be_aas_file.c \
  code/botlib/be_aas_main.c \
  code/botlib/be_aas_move.c \
  code/botlib/be_aas_optimize.c \
  code/botlib/be_aas_reach.c \
  code/botlib/be_aas_route.c \
  code/botlib/be_aas_routealt.c \
  code/botlib/be_aas_sample.c \
  code/botlib/be_ai_char.c \
  code/botlib/be_ai_chat.c \
  code/botlib/be_ai_gen.c \
  code/botlib/be_ai_goal.c \
  code/botlib/be_ai_move.c \
  code/botlib/be_ai_weap.c \
  code/botlib/be_ai_weight.c \
  code/botlib/be_ea.c \
  code/botlib/be_interface.c \
  code/botlib/l_crc.c \
  code/botlib/l_libvar.c \
  code/botlib/l_log.c \
  code/botlib/l_memory.c \
  code/botlib/l_precomp.c \
  code/botlib/l_script.c \
  code/botlib/l_struct.c \
  code/renderergl1/tr_animation.c \
  code/renderergl1/tr_bsp.c \
  code/renderergl1/tr_curve.c \
  code/renderergl1/tr_init.c \
  code/renderergl1/tr_light.c \
  code/renderergl1/tr_main.c \
  code/renderergl1/tr_marks.c \
  code/renderergl1/tr_mesh.c \
  code/renderergl1/tr_model.c \
  code/renderergl1/tr_model_iqm.c \
  code/renderergl1/tr_scene.c \
  code/renderergl1/tr_shade_calc.c \
  code/renderergl1/tr_shader.c \
  code/renderergl1/tr_backend.c \
  code/renderergl1/tr_cmds.c \
  code/renderergl1/tr_flares.c \
  code/renderergl1/tr_image.c \
  code/renderergl1/tr_shade.c \
  code/renderergl1/tr_shadows.c \
  code/renderergl1/tr_sky.c \
  code/renderergl1/tr_surface.c \
  code/renderergl1/tr_world.c \
  code/renderercommon/puff.c \
  code/renderercommon/tr_font.c \
  code/renderercommon/tr_image_bmp.c \
  code/renderercommon/tr_image_jpg.c \
  code/renderercommon/tr_image_pcx.c \
  code/renderercommon/tr_image_png.c \
  code/renderercommon/tr_image_pvr.c \
  code/renderercommon/tr_image_tga.c \
  code/renderercommon/tr_noise.c

ifeq ($(FLAVOR),dc)
IOQ3_SRCS += code/client/snd_codec_adp.c code/client/cl_split.c code/client/cl_sfd.c code/thirdparty/pl_mpeg/pl_mpeg.c
endif

# DC-only objects: their own TOC block, because the main TOC is almost full (see --no-multi-toc)
$(BUILD)/code/client/cl_split.o $(BUILD)/code/client/cl_sfd.o $(BUILD)/code/thirdparty/pl_mpeg/pl_mpeg.o: CFLAGS += -mminimal-toc

#--- PS3 port source files --------------------------------------------------------
PS3_SRCS := \
  code/sys/ps3_main.c \
  code/sys/ps3_sys.c \
  code/sys/ps3_glimp.c \
  code/input/ps3_input.c \
  code/input/ps3_osk.c \
  code/audio/ps3_snd.c \
  code/renderer/ps3_renderer.c \
  code/renderer/qgl_ps3.c \
  code/renderer/ps3_gl_stubs.c \
  code/gl/ps3gl_main.c \
  code/gl/ps3gl_states.c \
  code/gl/ps3gl_matrices.c \
  code/gl/ps3gl_vertices.c \
  code/gl/ps3gl_colors.c \
  code/gl/ps3gl_textures.c \
  code/gl/ps3gl_draw.c \
  code/gl/ps3gl_shaders.c

#--- PPC64-correct setjmp/longjmp replacement -------------------------------------
# Must be linked before libc.a for symbol override to work.
PS3_ASM_SRCS := code/sys/ps3_setjmp.S

#--- zlib detection ---------------------------------------------------------------
IOQ3_ZLIB_A := code/libs/zlib/zlib.h
IOQ3_ZLIB_B := code/zlib/zlib.h
IOQ3_ZLIB_C := code/thirdparty/zlib-1.3.1/zlib.h

ifneq ($(wildcard $(IOQ3_ZLIB_A)),)
  ZLIB_DIR      := code/libs/zlib
  ZLIB_CFLAGS   := -DUSE_INTERNAL_ZLIB -I$(ZLIB_DIR) \
                   -DZLIB_H_PATH=\"$(ZLIB_DIR)/zlib.h\"
  IOQ3_ZLIB_SRCS := $(wildcard $(ZLIB_DIR)/*.c)
  ZLIB_LIBS     :=
else ifneq ($(wildcard $(IOQ3_ZLIB_B)),)
  ZLIB_DIR      := code/zlib
  ZLIB_CFLAGS   := -DUSE_INTERNAL_ZLIB -I$(ZLIB_DIR) \
                   -DZLIB_H_PATH=\"$(ZLIB_DIR)/zlib.h\"
  IOQ3_ZLIB_SRCS := $(wildcard $(ZLIB_DIR)/*.c)
  ZLIB_LIBS     :=
else ifneq ($(wildcard $(IOQ3_ZLIB_C)),)
  ZLIB_DIR      := code/thirdparty/zlib-1.3.1
  ZLIB_CFLAGS   := -DUSE_INTERNAL_ZLIB -I$(ZLIB_DIR) \
                   -DZLIB_H_PATH=\"$(ZLIB_DIR)/zlib.h\"
  IOQ3_ZLIB_SRCS := $(wildcard $(ZLIB_DIR)/*.c)
  ZLIB_LIBS     :=
else ifneq ($(wildcard $(PORTLIBS_INC)/zlib.h),)
  ZLIB_DIR      := $(PORTLIBS_INC)
  ZLIB_CFLAGS   := -I$(PORTLIBS_INC)
  IOQ3_ZLIB_SRCS :=
  ZLIB_LIBS     := -L$(PORTLIBS_LIB) -lz
  $(info >>> Using ps3toolchain portlibs zlib)
else
  $(error "zlib.h not found. Build ps3libraries or provide zlib.")
endif

ZLIB_H_COPY  := code/qcommon/zlib.h
ZCONF_H_COPY := code/qcommon/zconf.h

#--- Internal libjpeg (jpeg-9f) ---------------------------------------------------
JPEG_DIR      := code/thirdparty/jpeg-9f
JPEG_CFLAGS   := -DUSE_INTERNAL_JPEG -DXMD_H -I$(JPEG_DIR)
IOQ3_JPEG_SRCS := $(wildcard $(JPEG_DIR)/j*.c)

#--- Vendored OGG + Vorbis --------------------------------------------------------
OGG_DIR    := code/thirdparty/libogg-1.3.6
VORBIS_DIR := code/thirdparty/libvorbis-1.3.7
MP3_DIR    := code/thirdparty/minimp3
OGG_CFLAGS := -I$(OGG_DIR)/include -I$(VORBIS_DIR)/include -I$(VORBIS_DIR)/lib -I$(MP3_DIR)
IOQ3_OGG_SRCS := \
  $(OGG_DIR)/src/bitwise.c \
  $(OGG_DIR)/src/framing.c \
  $(VORBIS_DIR)/lib/mdct.c \
  $(VORBIS_DIR)/lib/block.c \
  $(VORBIS_DIR)/lib/window.c \
  $(VORBIS_DIR)/lib/synthesis.c \
  $(VORBIS_DIR)/lib/info.c \
  $(VORBIS_DIR)/lib/floor0.c \
  $(VORBIS_DIR)/lib/floor1.c \
  $(VORBIS_DIR)/lib/res0.c \
  $(VORBIS_DIR)/lib/mapping0.c \
  $(VORBIS_DIR)/lib/registry.c \
  $(VORBIS_DIR)/lib/codebook.c \
  $(VORBIS_DIR)/lib/sharedbook.c \
  $(VORBIS_DIR)/lib/smallft.c \
  $(VORBIS_DIR)/lib/vorbisfile.c \
  $(VORBIS_DIR)/lib/analysis.c \
  $(VORBIS_DIR)/lib/bitrate.c \
  $(VORBIS_DIR)/lib/envelope.c \
  $(VORBIS_DIR)/lib/lpc.c \
  $(VORBIS_DIR)/lib/lsp.c \
  $(VORBIS_DIR)/lib/psy.c

#--- Compiler flags ---------------------------------------------------------------
ifeq ($(DEBUG),1)
  DEBUG_FLAG := -DPS3_DEBUG -g
  # UDPLOG=<PC address>: also send the log to UDP port 18194
  ifneq ($(UDPLOG),)
    DEBUG_FLAG += -DPS3_UDPLOG=\"$(UDPLOG)\"
  endif
else
  DEBUG_FLAG :=
endif

CFLAGS := \
  -O2 -Wall -Wno-unused-variable -Wno-missing-braces -Wno-cpp \
  -mno-altivec \
  $(DEBUG_FLAG) \
  -D__PS3__ -D__lv2ppu__ \
  $(DEFINES_EXTRA) \
  -DMAX_CLIENTS=8 \
  -DMAX_RAW_SAMPLES=8192 \
  -DBOTLIB -DUSE_CODEC_VORBIS=1 -DUSE_CODEC_OPUS=0 -DUSE_CODEC_MP3=1 -DUSE_OPENAL=0 \
  -DUSE_LOCAL_HEADERS \
  -DMIN_DEDICATED_COMHUNKMEGS=16 -DMIN_COMHUNKMEGS=16 \
  $(ZLIB_CFLAGS) \
  $(JPEG_CFLAGS) \
  $(OGG_CFLAGS) \
  -include $(PORTDIR)/code/sys/ps3_platform.h \
  -I$(PORTDIR)/code/sys/include \
  -I$(PORTDIR)/code \
  -I$(PORTDIR)/code/gl \
  -Icode \
  -Icode/sys \
  -Icode/qcommon \
  -Icode/client \
  -Icode/renderercommon \
  -Icode/renderergl1 \
  -Icode/botlib \
  -I$(PSL1GHT_INC) \
  -I$(PORTLIBS_INC)

# VMX/AltiVec variant: same flags but -mno-altivec replaced by -maltivec.
# Used only for files that contain explicit VMX intrinsics.
CFLAGS_VMX := $(filter-out -mno-altivec,$(CFLAGS)) -maltivec

CXXFLAGS := $(CFLAGS)

#--- QVM JIT (vm_powerpc.c, cvar ps3_vmjit): not built, VMJIT=1 brings it back. .text slot per VM in KB, ----
# "ui cgame qagame"; 0 = no slot, that VM stays interpreted. The slots are loaded EBOOT image: they come out of the free pool.
VMJIT ?= 0
ifeq ($(VMJIT),1)
ifeq ($(FLAVOR),ta)
  VMJIT_KB := 768 1280 0
  VMJIT_DEFAULT := 0
else ifeq ($(FLAVOR),oa)
  VMJIT_KB := 768 1024 0
  VMJIT_DEFAULT := 0
else ifeq ($(FLAVOR),classic)
  VMJIT_KB := 768 768 1024
  VMJIT_DEFAULT := 0
else ifeq ($(FLAVOR),ef)
  VMJIT_KB := 1024 1024 1280
  VMJIT_DEFAULT := 0
else
  VMJIT_KB := 768 768 0
  VMJIT_DEFAULT := 0
endif
VMJIT_CFLAGS := -DVMJIT_UI_KB=$(word 1,$(VMJIT_KB)) -DVMJIT_CGAME_KB=$(word 2,$(VMJIT_KB)) \
  -DVMJIT_GAME_KB=$(word 3,$(VMJIT_KB))
# ps3_vmjit's default (vm.c) per flavor; 0 puts that flavor back on the interpreter
CFLAGS     += -DPS3_VMJIT -DPS3_VMJIT_DEFAULT=$(VMJIT_DEFAULT)
CFLAGS_VMX += -DPS3_VMJIT
IOQ3_SRCS  += code/qcommon/vm_powerpc.c
endif

#--- Linked-in native qagame (vm_game 0): Q3/TA build code/game (TA -DMISSIONPACK), OA its code/oa/.
# Not EF (no Holomatch game source; ioEF ships Q3's) or Classic (proto-43 matches neither).
# DC builds game, cgame and ui from code/dc/, and its disc has no QVM to fall back to, so there is no =0.
ifneq ($(filter $(FLAVOR),q3 ta oa),)
  NATIVE_GAME ?= 1
endif
ifeq ($(FLAVOR),dc)
  override NATIVE_GAME := 1
  override NATIVE_CGAME := 1
  NATIVE_UI := 1
endif

ifeq ($(NATIVE_GAME),1)
ifeq ($(FLAVOR),oa)
# OA gamecode: oa-0.8.8 branch verbatim, not master (OAX: 48 animations, retail cgame wants 34); the code/oa/code/*
# + code/oa/ui layout keeps its includes inside. List = Q3GOBJ_ + g_syscalls.o (bg_lib.c is Q3_VM-only; no g_mem/g_rankings).
GAME_SRCS := \
  code/oa/code/game/g_main.c \
  code/oa/code/game/g_syscalls.c \
  code/oa/code/game/ai_chat.c \
  code/oa/code/game/ai_cmd.c \
  code/oa/code/game/ai_dmnet.c \
  code/oa/code/game/ai_dmq3.c \
  code/oa/code/game/ai_main.c \
  code/oa/code/game/ai_team.c \
  code/oa/code/game/ai_vcmd.c \
  code/oa/code/game/bg_alloc.c \
  code/oa/code/game/bg_misc.c \
  code/oa/code/game/bg_pmove.c \
  code/oa/code/game/bg_slidemove.c \
  code/oa/code/game/g_active.c \
  code/oa/code/game/g_admin.c \
  code/oa/code/game/g_arenas.c \
  code/oa/code/game/g_bot.c \
  code/oa/code/game/g_client.c \
  code/oa/code/game/g_cmds.c \
  code/oa/code/game/g_cmds_ext.c \
  code/oa/code/game/g_combat.c \
  code/oa/code/game/g_fileops.c \
  code/oa/code/game/g_items.c \
  code/oa/code/game/g_killspree.c \
  code/oa/code/game/g_misc.c \
  code/oa/code/game/g_missile.c \
  code/oa/code/game/g_mover.c \
  code/oa/code/game/g_playerstore.c \
  code/oa/code/game/g_session.c \
  code/oa/code/game/g_spawn.c \
  code/oa/code/game/g_svcmds.c \
  code/oa/code/game/g_svcmds_ext.c \
  code/oa/code/game/g_target.c \
  code/oa/code/game/g_team.c \
  code/oa/code/game/g_trigger.c \
  code/oa/code/game/g_unlagged.c \
  code/oa/code/game/g_utils.c \
  code/oa/code/game/g_vote.c \
  code/oa/code/game/g_weapon.c \
  code/oa/code/qcommon/q_math.c \
  code/oa/code/qcommon/q_shared.c
else ifeq ($(FLAVOR),dc)
GAME_SRCS := \
  $(wildcard code/dc/game/*.c) \
  code/dc/shared/dc_info.c \
  code/game/g_syscalls.c \
  code/qcommon/q_math.c \
  code/qcommon/q_shared.c
else
GAME_SRCS := \
  code/game/g_main.c \
  code/game/g_syscalls.c \
  code/game/ai_chat.c \
  code/game/ai_cmd.c \
  code/game/ai_dmnet.c \
  code/game/ai_dmq3.c \
  code/game/ai_main.c \
  code/game/ai_team.c \
  code/game/ai_vcmd.c \
  code/game/bg_misc.c \
  code/game/bg_pmove.c \
  code/game/bg_slidemove.c \
  code/game/g_active.c \
  code/game/g_arenas.c \
  code/game/g_bot.c \
  code/game/g_client.c \
  code/game/g_cmds.c \
  code/game/g_combat.c \
  code/game/g_items.c \
  code/game/g_mem.c \
  code/game/g_misc.c \
  code/game/g_missile.c \
  code/game/g_mover.c \
  code/game/g_session.c \
  code/game/g_spawn.c \
  code/game/g_svcmds.c \
  code/game/g_target.c \
  code/game/g_team.c \
  code/game/g_trigger.c \
  code/game/g_utils.c \
  code/game/g_weapon.c \
  code/qcommon/q_math.c \
  code/qcommon/q_shared.c
endif

CFLAGS     += -DPS3_NATIVE_GAME
CFLAGS_VMX += -DPS3_NATIVE_GAME
# -fno-common: every global must land in .bss so the ld script can bracket it. -mminimal-toc: the
# engine alone sits ~3 KB under the 64 KB single-TOC limit, these objects push it over (--no-multi-toc).
GAME_CFLAGS := $(CFLAGS) -DQAGAME -fno-common -mminimal-toc
# MISSIONPACK selects TA's game rules inside code/game, exactly as the Q3 SDK
# builds missionpack/vm/qagame.qvm. Engine objects must NOT get this define.
ifeq ($(FLAVOR),ta)
GAME_CFLAGS += -DMISSIONPACK
endif
ifeq ($(FLAVOR),dc)
GAME_CFLAGS += -fno-strict-aliasing
endif
GAME_OBJS   := $(patsubst %.c,$(BUILD)/qagame/%.o,$(GAME_SRCS))
GAME_LDS    := code/sys/ps3_qagame.ld
GAME_NATIVE_OBJ := $(BUILD)/qagame_native.o
endif

#--- Linked-in native cgame (vm_cgame 0): same flavors and gamecode as the native qagame. VM_Create runs it
# only for a known retail cgame pak checksum (vm.c), on pure servers too; any other cgame.qvm stays a QVM.
ifneq ($(filter $(FLAVOR),q3 ta oa),)
  NATIVE_CGAME ?= 1
endif

ifeq ($(NATIVE_CGAME),1)
ifeq ($(FLAVOR),oa)
# oa-0.8.8's Q3CGOBJ_ + cg_syscalls.o (no bg_lib.c, as for the game)
CGAME_SRCS := \
  code/oa/code/cgame/cg_main.c \
  code/oa/code/cgame/cg_syscalls.c \
  code/oa/code/game/bg_misc.c \
  code/oa/code/game/bg_pmove.c \
  code/oa/code/game/bg_slidemove.c \
  code/oa/code/cgame/cg_challenges.c \
  code/oa/code/cgame/cg_consolecmds.c \
  code/oa/code/cgame/cg_draw.c \
  code/oa/code/cgame/cg_drawtools.c \
  code/oa/code/cgame/cg_effects.c \
  code/oa/code/cgame/cg_ents.c \
  code/oa/code/cgame/cg_event.c \
  code/oa/code/cgame/cg_info.c \
  code/oa/code/cgame/cg_localents.c \
  code/oa/code/cgame/cg_marks.c \
  code/oa/code/cgame/cg_players.c \
  code/oa/code/cgame/cg_playerstate.c \
  code/oa/code/cgame/cg_predict.c \
  code/oa/code/cgame/cg_scoreboard.c \
  code/oa/code/cgame/cg_servercmds.c \
  code/oa/code/cgame/cg_snapshot.c \
  code/oa/code/cgame/cg_unlagged.c \
  code/oa/code/cgame/cg_view.c \
  code/oa/code/cgame/cg_weapons.c \
  code/oa/code/qcommon/q_math.c \
  code/oa/code/qcommon/q_shared.c
else ifeq ($(FLAVOR),dc)
CGAME_SRCS := \
  $(wildcard code/dc/cgame/*.c) \
  code/dc/shared/dc_draw.c \
  code/dc/game/bg_itemlist.c \
  code/dc/game/bg_misc.c \
  code/dc/game/bg_pmove.c \
  code/dc/game/bg_slidemove.c \
  code/cgame/cg_syscalls.c \
  code/qcommon/q_math.c \
  code/qcommon/q_shared.c
else
CGAME_SRCS := \
  code/cgame/cg_main.c \
  code/cgame/cg_syscalls.c \
  code/game/bg_misc.c \
  code/game/bg_pmove.c \
  code/game/bg_slidemove.c \
  code/cgame/cg_consolecmds.c \
  code/cgame/cg_draw.c \
  code/cgame/cg_drawtools.c \
  code/cgame/cg_effects.c \
  code/cgame/cg_ents.c \
  code/cgame/cg_event.c \
  code/cgame/cg_info.c \
  code/cgame/cg_localents.c \
  code/cgame/cg_marks.c \
  code/cgame/cg_particles.c \
  code/cgame/cg_players.c \
  code/cgame/cg_playerstate.c \
  code/cgame/cg_predict.c \
  code/cgame/cg_scoreboard.c \
  code/cgame/cg_servercmds.c \
  code/cgame/cg_snapshot.c \
  code/cgame/cg_view.c \
  code/cgame/cg_weapons.c \
  code/qcommon/q_math.c \
  code/qcommon/q_shared.c
# TA's cgame draws its HUD and scoreboard through the .menu code, as the SDK builds missionpack/vm/cgame.qvm
ifeq ($(FLAVOR),ta)
CGAME_SRCS += code/cgame/cg_newdraw.c code/ui/ui_shared.c
endif
endif

CFLAGS     += -DPS3_NATIVE_CGAME
CFLAGS_VMX += -DPS3_NATIVE_CGAME
CGAME_CFLAGS := $(CFLAGS) -DCGAME -fno-common -mminimal-toc
ifeq ($(FLAVOR),ta)
CGAME_CFLAGS += -DMISSIONPACK
endif
ifeq ($(FLAVOR),dc)
CGAME_CFLAGS += -fno-strict-aliasing
endif
CGAME_OBJS   := $(patsubst %.c,$(BUILD)/cgame/%.o,$(CGAME_SRCS))
CGAME_LDS    := code/sys/ps3_cgame.ld
CGAME_NATIVE_OBJ := $(BUILD)/cgame_native.o
endif

#--- Linked-in native ui, DC only
ifeq ($(NATIVE_UI),1)
UI_SRCS := \
  $(wildcard code/dc/ui/*.c) \
  code/dc/shared/dc_draw.c \
  code/dc/shared/dc_info.c \
  code/dc/game/bg_itemlist.c \
  code/ui/ui_syscalls.c \
  code/qcommon/q_math.c \
  code/qcommon/q_shared.c

CFLAGS     += -DPS3_NATIVE_UI
CFLAGS_VMX += -DPS3_NATIVE_UI
UI_CFLAGS := $(CFLAGS) -DUI -fno-common -mminimal-toc -fno-strict-aliasing
UI_OBJS   := $(patsubst %.c,$(BUILD)/ui/%.o,$(UI_SRCS))
UI_LDS    := code/sys/ps3_ui.ld
UI_NATIVE_OBJ := $(BUILD)/ui_native.o
endif

# --no-multi-toc: small-model only, so a .got over 64 KB makes ld split the TOC with r2off stubs, which
# hang the PS3 at boot. Fail the link instead; if it fires, shrink TOC use (-mminimal-toc), keep the flag.
LDFLAGS := \
  -Wl,--no-multi-toc \
  -L$(PSL1GHT_LIB) \
  -L$(PORTLIBS_LIB) \
  -Wl,--wrap,CL_GenerateQKey \
  -Wl,--wrap,Com_Printf

LIBS := \
  -lrsx -lgcm_sys -lio -laudio -lsysutil \
  -lrt -llv2 -lnet -lnetctl -lsysmodule \
  $(ZLIB_LIBS) -lpng -lz -lm

#--- Source collection ------------------------------------------------------------
ALL_SRCS := $(PS3_SRCS) $(IOQ3_SRCS) $(IOQ3_ZLIB_SRCS) $(IOQ3_JPEG_SRCS) $(IOQ3_OGG_SRCS)

OBJS     := $(patsubst %.c,$(BUILD)/%.o,$(ALL_SRCS))
ASM_OBJS := $(patsubst %.S,$(BUILD)/%.o,$(PS3_ASM_SRCS))

#--- Phony targets ----------------------------------------------------------------
.PHONY: all clean pkg self install prebuild

all: $(BUILD)/$(TARGET).elf

#--- Prebuild: copy zlib headers next to unzip.h ----------------------------------
prebuild:
	@cp $(ZLIB_DIR)/zlib.h $(ZLIB_H_COPY) 2>/dev/null || true
	@test -f $(ZLIB_DIR)/zconf.h && cp $(ZLIB_DIR)/zconf.h $(ZCONF_H_COPY) || true

#--- Link -------------------------------------------------------------------------
$(BUILD)/$(TARGET).elf: prebuild $(ASM_OBJS) $(OBJS) $(GAME_NATIVE_OBJ) $(CGAME_NATIVE_OBJ) $(UI_NATIVE_OBJ)
	@echo "Linking $@"
	$(LD) $(CFLAGS) $(LDFLAGS) $(filter %.o,$^) $(LIBS) -o $@

ifeq ($(NATIVE_GAME),1)
$(BUILD)/qagame/%.o: %.c
	@mkdir -p $(dir $@)
	@echo "CC $< [qagame]"
	@$(CC) $(GAME_CFLAGS) -c $< -o $@

# Plain ld, not gcc: the PSL1GHT gcc specs inject lv2.ld, which swallows the bracket script.
# Then hide all game symbols but the entry points/brackets, so q_shared/Com_Printf can't clash.
$(GAME_NATIVE_OBJ): $(GAME_OBJS) $(GAME_LDS)
	@echo "LD $@ [qagame]"
	@$(PREFIX)ld -r -T $(GAME_LDS) $(GAME_OBJS) -o $(BUILD)/qagame_partial.o
	@$(OBJCOPY) --redefine-sym dllEntry=qagame_dllEntry --redefine-sym vmMain=qagame_vmMain \
	  $(BUILD)/qagame_partial.o $(BUILD)/qagame_renamed.o
	@$(OBJCOPY) -G qagame_dllEntry -G qagame_vmMain \
	  -G __qagame_data_start -G __qagame_data_end \
	  -G __qagame_bss_start -G __qagame_bss_end \
	  $(BUILD)/qagame_renamed.o $@
endif

ifeq ($(NATIVE_CGAME),1)
$(BUILD)/cgame/%.o: %.c
	@mkdir -p $(dir $@)
	@echo "CC $< [cgame]"
	@$(CC) $(CGAME_CFLAGS) -c $< -o $@

# Same partial link and symbol hiding as the qagame blob
$(CGAME_NATIVE_OBJ): $(CGAME_OBJS) $(CGAME_LDS)
	@echo "LD $@ [cgame]"
	@$(PREFIX)ld -r -T $(CGAME_LDS) $(CGAME_OBJS) -o $(BUILD)/cgame_partial.o
	@$(OBJCOPY) --redefine-sym dllEntry=cgame_dllEntry --redefine-sym vmMain=cgame_vmMain \
	  $(BUILD)/cgame_partial.o $(BUILD)/cgame_renamed.o
	@$(OBJCOPY) -G cgame_dllEntry -G cgame_vmMain \
	  -G __cgame_data_start -G __cgame_data_end \
	  -G __cgame_bss_start -G __cgame_bss_end \
	  $(BUILD)/cgame_renamed.o $@
endif

ifeq ($(NATIVE_UI),1)
$(BUILD)/ui/%.o: %.c
	@mkdir -p $(dir $@)
	@echo "CC $< [ui]"
	@$(CC) $(UI_CFLAGS) -c $< -o $@

# Same partial link and symbol hiding as the qagame blob
$(UI_NATIVE_OBJ): $(UI_OBJS) $(UI_LDS)
	@echo "LD $@ [ui]"
	@$(PREFIX)ld -r -T $(UI_LDS) $(UI_OBJS) -o $(BUILD)/ui_partial.o
	@$(OBJCOPY) --redefine-sym dllEntry=ui_dllEntry --redefine-sym vmMain=ui_vmMain \
	  $(BUILD)/ui_partial.o $(BUILD)/ui_renamed.o
	@$(OBJCOPY) -G ui_dllEntry -G ui_vmMain \
	  -G __ui_data_start -G __ui_data_end \
	  -G __ui_bss_start -G __ui_bss_end \
	  $(BUILD)/ui_renamed.o $@
endif

#--- Assembly files: must NOT use $(CFLAGS) ---------------------------------------
ASFLAGS := -mno-altivec

$(BUILD)/%.o: %.S
	@mkdir -p $(dir $@)
	@echo "AS $<"
	@$(CC) $(ASFLAGS) -c $< -o $@

# Default C rule
$(BUILD)/%.o: %.c
	@mkdir -p $(dir $@)
	@echo "CC $<"
	@$(CC) $(CFLAGS) -c $< -o $@

# Bundled pk3 headers (generated per build flavor into $(BUILD)/)
$(BUILD)/pak9_ps3_embedded.h: fixes/baseq3/pak9-ps3.pk3
	@mkdir -p $(dir $@)
	@echo "GEN $@"
	@python3 -c "import sys; d=open(sys.argv[1],'rb').read(); n=sys.argv[2]; print('static const unsigned char '+n+'[] = {'+','.join(str(b) for b in d)+'};'); print('static const unsigned int '+n+'_len = '+str(len(d))+';'); print('static const unsigned int '+n+'_csum = '+str(sum(d))+'u;')" fixes/baseq3/pak9-ps3.pk3 pak9_ps3_data > $@

$(BUILD)/pak4_ps3_embedded.h: fixes/missionpack/pak4-ps3.pk3
	@mkdir -p $(dir $@)
	@echo "GEN $@"
	@python3 -c "import sys; d=open(sys.argv[1],'rb').read(); n=sys.argv[2]; print('static const unsigned char '+n+'[] = {'+','.join(str(b) for b in d)+'};'); print('static const unsigned int '+n+'_len = '+str(len(d))+';'); print('static const unsigned int '+n+'_csum = '+str(sum(d))+'u;')" fixes/missionpack/pak4-ps3.pk3 pak4_ps3_data > $@

$(BUILD)/zpack_classic_embedded.h: fixes/baseq3/zpack-classic.pk3
	@mkdir -p $(dir $@)
	@echo "GEN $@"
	@python3 -c "import sys; d=open(sys.argv[1],'rb').read(); n=sys.argv[2]; print('static const unsigned char '+n+'[] = {'+','.join(str(b) for b in d)+'};'); print('static const unsigned int '+n+'_len = '+str(len(d))+';'); print('static const unsigned int '+n+'_csum = '+str(sum(d))+'u;')" fixes/baseq3/zpack-classic.pk3 zpack_classic_data > $@

# Port-specific files need network shim
ifeq ($(TA),1)
PS3_MAIN_EMBEDDED_DEPS := $(BUILD)/pak9_ps3_embedded.h $(BUILD)/pak4_ps3_embedded.h
else ifeq ($(CLASSIC),1)
PS3_MAIN_EMBEDDED_DEPS := $(BUILD)/zpack_classic_embedded.h
else ifeq ($(DC),1)
PS3_MAIN_EMBEDDED_DEPS :=
else ifeq ($(EF),1)
PS3_MAIN_EMBEDDED_DEPS :=
else ifeq ($(RA),1)
PS3_MAIN_EMBEDDED_DEPS :=
else
PS3_MAIN_EMBEDDED_DEPS := $(BUILD)/pak9_ps3_embedded.h
endif

$(BUILD)/code/sys/ps3_main.o: code/sys/ps3_main.c $(PS3_MAIN_EMBEDDED_DEPS)
	@mkdir -p $(dir $@)
	@echo "CC $<"
	@$(CC) $(CFLAGS) -DPS3_INCLUDE_NET -I$(BUILD) -c $< -o $@

$(BUILD)/code/qcommon/net_ip.o: code/qcommon/net_ip.c
	@mkdir -p $(dir $@)
	@echo "CC $<"
	@$(CC) $(CFLAGS) -DPS3_INCLUDE_NET -c $< -o $@

# VMX-enabled files: compiled with -maltivec instead of -mno-altivec
$(BUILD)/code/audio/ps3_snd.o: code/audio/ps3_snd.c
	@mkdir -p $(dir $@)
	@echo "CC $< [vmx]"
	@$(CC) $(CFLAGS_VMX) -c $< -o $@

# QVM JIT: its own TOC block (-mminimal-toc, see --no-multi-toc) and the code slot sizes
$(BUILD)/code/qcommon/vm_powerpc.o: code/qcommon/vm_powerpc.c
	@mkdir -p $(dir $@)
	@echo "CC $< [jit]"
	@$(CC) $(CFLAGS) -mminimal-toc $(VMJIT_CFLAGS) -c $< -o $@


# common.c with overridden memory constants
$(BUILD)/code/qcommon/common.o: code/qcommon/common.c
	@mkdir -p $(dir $@)
	@echo "CC $< [ps3-patched]"
	@$(CC) $(CFLAGS) \
	       -UMIN_COMHUNKMEGS -DMIN_COMHUNKMEGS=16 \
	       -UMIN_DEDICATED_COMHUNKMEGS -DMIN_DEDICATED_COMHUNKMEGS=16 \
	       -c $< -o $@

#--- self / install / pkg ---------------------------------------------------------
self: $(BUILD)/$(TARGET).elf
	@echo "Running sprxlinker..."
	$(SPRXLINK) $(BUILD)/$(TARGET).elf
	@echo "Creating SELF..."
	$(FSELF) $(BUILD)/$(TARGET).elf $(BUILD)/EBOOT.BIN
	@echo "Done: $(BUILD)/EBOOT.BIN"

install: self
	@echo "Creating install directory..."
	@mkdir -p $(BUILD)/install/USRDIR
	@cp $(BUILD)/EBOOT.BIN $(BUILD)/install/USRDIR/EBOOT.BIN
	@cp $(ICON0) $(BUILD)/install/ICON0.PNG
	python3 $(PORTDIR)/make_sfo.py $(BUILD)/install/PARAM.SFO --title "$(TITLE)" --appid "$(TITLE_ID)"
	@echo ""
	@echo "Done. FTP the contents of $(BUILD)/install/ to:"
	@echo "  /dev_hdd0/game/$(TITLE_ID)/"

pkg: $(BUILD)/$(TARGET).elf
	@echo "Running sprxlinker..."
	$(SPRXLINK) $(BUILD)/$(TARGET).elf
	@echo "Creating NPDRM SELF..."
	@mkdir -p $(BUILD)/pkg/USRDIR
	$(MAKE_SELF_NPDRM) $(BUILD)/$(TARGET).elf $(BUILD)/pkg/USRDIR/EBOOT.BIN $(CONTENT_ID)
	@echo "Creating SFO..."
	python3 $(PORTDIR)/make_sfo.py $(BUILD)/pkg/PARAM.SFO --title "$(TITLE)" --appid "$(TITLE_ID)"
	@echo "Copying ICON0.PNG..."
	@cp $(ICON0) $(BUILD)/pkg/ICON0.PNG
	@echo "Creating PKG..."
	python3 $(PS3DEV)/bin/pkg.py --contentid $(CONTENT_ID) $(BUILD)/pkg/ $(BUILD)/$(TARGET).pkg
	@echo "Done: $(BUILD)/$(TARGET).pkg"

#--- Clean -- wipes all flavor build dirs -----------------------------------------
clean:
	@rm -rf build/ build_oa/ build_ta/ build_qc/ build_ef/ build_dc/
	@rm -f $(ZLIB_H_COPY) $(ZCONF_H_COPY)
	@echo "Cleaned."
