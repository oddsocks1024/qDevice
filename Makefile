# Makefile for Q-Device
# Uses vamos to run EVO compiler

EVO_PATH = $(abspath E/EVO)
SRC_PATH = $(abspath src)

# Vamos base command with volumes and EMODULES assign
# WORK: points to src/ for correct */ path resolution
VAMOS = vamos -m 4096 -V EVO:$(EVO_PATH) -V WORK:$(SRC_PATH) -a EMODULES:EVO:Modules
EVO = EVO:Bin/EVO

QUIET = QUIET

# Aminet base URL (direct download, not package pages)
AMINET = https://aminet.net

# Toolchain archives
ARCHIVES = E/evo.lha E/AmiTCP_beta.lha E/BetterString_E.lha E/mui38dev-E.lha E/MiamiSDK.lha

# Module files (compiled from .e sources)
SCSI_MODULES = src/scsi/opcodes.m src/scsi/params.m src/scsi/headers.m
LISTVIEW_MODULES = src/listview/outlist.m
HANDLER_MODULES = src/handlers/inquiry.m src/handlers/capacity.m src/handlers/defects.m \
                  src/handlers/toc.m src/handlers/atip.m src/handlers/sense.m \
                  src/handlers/modesense.m src/handlers/logs.m

ALL_MODULES = $(SCSI_MODULES) $(LISTVIEW_MODULES) $(HANDLER_MODULES)

# Main target
all: src/Q-Device

# Main executable
src/Q-Device: $(ALL_MODULES) src/Q-Device.e
	@echo 'Compiling Q-Device'
	$(VAMOS) --cwd WORK: $(EVO) Q-Device LARGE $(QUIET)

# SCSI modules
src/scsi/opcodes.m: src/scsi/opcodes.e
	@echo 'Compiling scsi/opcodes.m'
	$(VAMOS) --cwd WORK:scsi $(EVO) opcodes $(QUIET)

src/scsi/params.m: src/scsi/params.e
	@echo 'Compiling scsi/params.m'
	$(VAMOS) --cwd WORK:scsi $(EVO) params $(QUIET)

src/scsi/headers.m: src/scsi/headers.e
	@echo 'Compiling scsi/headers.m'
	$(VAMOS) --cwd WORK:scsi $(EVO) headers $(QUIET)

# Listview modules
src/listview/outlist.m: src/listview/outlist.e
	@echo 'Compiling listview/outlist.m'
	$(VAMOS) --cwd WORK:listview $(EVO) outlist $(QUIET)

# Handler modules (use */ imports, must compile from handlers dir)
src/handlers/inquiry.m: src/handlers/inquiry.e src/scsi/headers.m
	@echo 'Compiling handlers/inquiry.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) inquiry $(QUIET)

src/handlers/capacity.m: src/handlers/capacity.e src/listview/outlist.m
	@echo 'Compiling handlers/capacity.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) capacity $(QUIET)

src/handlers/defects.m: src/handlers/defects.e src/scsi/headers.m
	@echo 'Compiling handlers/defects.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) defects $(QUIET)

src/handlers/toc.m: src/handlers/toc.e src/listview/outlist.m
	@echo 'Compiling handlers/toc.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) toc $(QUIET)

src/handlers/atip.m: src/handlers/atip.e src/listview/outlist.m
	@echo 'Compiling handlers/atip.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) atip $(QUIET)

src/handlers/sense.m: src/handlers/sense.e src/listview/outlist.m
	@echo 'Compiling handlers/sense.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) sense $(QUIET)

src/handlers/modesense.m: src/handlers/modesense.e src/listview/outlist.m
	@echo 'Compiling handlers/modesense.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) modesense LARGE $(QUIET)

src/handlers/logs.m: src/handlers/logs.e src/listview/outlist.m
	@echo 'Compiling handlers/logs.m'
	$(VAMOS) --cwd WORK:handlers $(EVO) logs $(QUIET)

clean:
	rm -f $(ALL_MODULES) src/Q-Device

#
# Toolchain setup
#

# Download archives from Aminet
E/evo.lha:
	@mkdir -p E
	curl -L -o $@ $(AMINET)/dev/e/evo.lha

E/AmiTCP_beta.lha:
	@mkdir -p E
	curl -L -o $@ $(AMINET)/dev/e/AmiTCP_beta.lha

E/BetterString_E.lha:
	@mkdir -p E
	curl -L -o $@ $(AMINET)/dev/e/BetterString_E.lha

E/mui38dev-E.lha:
	@mkdir -p E
	curl -L -o $@ $(AMINET)/dev/mui/mui38dev-E.lha

E/MiamiSDK.lha:
	@mkdir -p E
	curl -L -o $@ $(AMINET)/comm/tcp/MiamiSDK211.lha

# Extract EVO compiler
E/EVO/Bin/EVO: E/evo.lha
	@echo 'Extracting EVO compiler'
	@mkdir -p E/EVO
	cd E/EVO && lha xq ../evo.lha

# Extract AmiTCP E modules
E/EVO/Modules/AmiTCP: E/AmiTCP_beta.lha E/EVO/Bin/EVO
	@echo 'Extracting AmiTCP modules'
	cd E && lha xq AmiTCP_beta.lha 'Modules/*'
	@cp -r E/Modules/AmiTCP E/EVO/Modules/
	@rm -rf E/Modules E/AmiTCP.beta.readme
	@touch $@

# Extract BetterString MUI module
E/EVO/Modules/mui/betterstring_mcc.m: E/BetterString_E.lha E/EVO/Bin/EVO
	@echo 'Extracting BetterString module'
	cd E && lha xq BetterString_E.lha '*/emodules/*'
	@mkdir -p E/EVO/Modules/mui
	@cp E/BetterString_E/emodules/mui/*.m E/EVO/Modules/mui/
	@rm -rf E/BetterString_E

# Extract MUI 3.8 modules
E/EVO/Modules/libraries/mui.m: E/mui38dev-E.lha E/EVO/Bin/EVO
	@echo 'Extracting MUI 3.8 modules'
	cd E && lha xq mui38dev-E.lha 'Amiga-E/Modules/*'
	@cp -r E/Amiga-E/Modules/* E/EVO/Modules/
	@rm -rf E/Amiga-E E/Amiga-E.info

# Extract MiamiSDK and generate socket module
E/MiamiSDK/fd/socket_lib.fd: E/MiamiSDK.lha
	@echo 'Extracting MiamiSDK'
	cd E && lha xq MiamiSDK.lha

# Generate socket module for miami/netinclude/pragmas (uses bsdsocket.library)
# Generate with SocketBase, then patch library name to bsdsocket.library
E/EVO/Modules/miami/netinclude/pragmas/socket.m: E/MiamiSDK/fd/socket_lib.fd E/EVO/Bin/EVO
	@echo 'Generating Miami socket pragma module'
	@mkdir -p E/EVO/Modules/miami/netinclude/pragmas
	$(VAMOS) --cwd WORK: -V WORK:E/MiamiSDK/fd E/EVO/Bin/FDtoM socket_lib.fd
	@sed 's/socket\.library/bsdsocket.library/' E/MiamiSDK/fd/socket.m > E/EVO/Modules/miami/netinclude/pragmas/socket.m
	@rm -f E/MiamiSDK/fd/socket.m E/MiamiSDK/fd/socket_lvo.m

# Main toolchain setup target
toolchain: E/EVO/Bin/EVO E/EVO/Modules/AmiTCP E/EVO/Modules/mui/betterstring_mcc.m \
           E/EVO/Modules/libraries/mui.m E/EVO/Modules/miami/netinclude/pragmas/socket.m
	@echo 'Toolchain setup complete'

# Clean toolchain (remove E/ directory)
toolchain-clean:
	rm -rf E/

.PHONY: all clean toolchain toolchain-clean
