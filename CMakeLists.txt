cmake_minimum_required(VERSION 3.14)
project(ChatUiPlugin LANGUAGES CXX)

if(DEFINED ENV{LOGOS_MODULE_BUILDER_ROOT})
    include($ENV{LOGOS_MODULE_BUILDER_ROOT}/cmake/LogosModule.cmake)
else()
    message(FATAL_ERROR "LogosModule.cmake not found. Set LOGOS_MODULE_BUILDER_ROOT.")
endif()

file(READ "${CMAKE_CURRENT_SOURCE_DIR}/metadata.json" METADATA_JSON)
string(JSON MODULE_NAME GET "${METADATA_JSON}" name)

logos_module(
    NAME ${MODULE_NAME}
    REP_FILE src/ChatBackend.rep
    SOURCES
        src/ChatBackend.h
        src/ChatBackend.cpp
        src/ConversationListModel.h
        src/ConversationListModel.cpp
        src/MessageListModel.h
        src/MessageListModel.cpp
        src/MemberListModel.h
        src/MemberListModel.cpp
        src/NameBook.h
        src/NameBook.cpp
        src/TimeFormat.h
        src/TimeFormat.cpp
        src/Identity.h
        src/Identity.cpp
        src/SessionLogFiles.h
        src/SessionLogFiles.cpp
        src/ErrorLog.h
        src/ErrorLog.cpp
        src/RunLog.h
        src/RunLog.cpp
        src/ProcessLog.h
        src/ProcessLog.cpp
    INCLUDE_DIRS
        src
)

# Dev-only QML tooling. Registers the pure-QML ChatUi module as a proper Qt QML
# module so the generated all_qmllint target and .qmltypes can check it
# (NO_PLUGIN + linter-only: nothing here is shipped). OFF by default, so the
# build the bundle uses (Qt Core + RemoteObjects, driven by logos_module above)
# never enters this branch and the packaged .lgx is byte-identical. Enable in a
# Qt6 Qml/Quick environment with -DCHAT_UI_QML_DEVTOOLS=ON, and point qmllint at
# the design system via QML_IMPORT_PATH=<app>/lib so `import Logos.Theme`
# resolves. The runtime module identity is the hand-written src/qml/ChatUi/qmldir,
# not the qmldir this target generates.
option(CHAT_UI_QML_DEVTOOLS "Register chat-ui QML for qmllint/qmltypes (dev only, not shipped)" OFF)
if(CHAT_UI_QML_DEVTOOLS)
    find_package(Qt6 REQUIRED COMPONENTS Qml Quick)
    qt_standard_project_setup(REQUIRES 6.5)
    set_source_files_properties(src/qml/ChatUi/ChatTheme.qml
        PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
    qt_add_qml_module(chat_ui_qml_devtools
        URI ChatUi
        VERSION 1.0
        NO_PLUGIN
        QML_FILES
            src/qml/ChatUi/ChatTheme.qml
            src/qml/ChatUi/ChatStore.qml
            src/qml/ChatUi/PanelHeader.qml
            src/qml/ChatUi/DetailRow.qml
            src/qml/ChatUi/DetailsPanel.qml
            src/qml/ChatUi/ChatIconButton.qml
            src/qml/ChatUi/Avatar.qml
            src/qml/ChatUi/AccountCard.qml
            src/qml/ChatUi/EmptyState.qml
            src/qml/ChatUi/ClipboardProxy.qml
            src/qml/ChatUi/ChatMenuItem.qml
            src/qml/ChatUi/MessageComposer.qml
            src/qml/ChatUi/MessageDelegate.qml
            src/qml/ChatUi/DayChip.qml
            src/qml/ChatUi/Facepile.qml
            src/qml/ChatUi/ThreadHeader.qml
            src/qml/ChatUi/MessageSkeleton.qml
            src/qml/ChatUi/ConversationDelegate.qml
            src/qml/ChatUi/MemberDelegate.qml
            src/qml/ChatUi/ConversationsPane.qml
            src/qml/ChatUi/MessageThreadPane.qml
            src/qml/ChatUi/RejoinBar.qml
            src/qml/ChatUi/MembersPane.qml
            src/qml/ChatUi/NewConversationDialog.qml
            src/qml/ChatUi/NewGroupDialog.qml
            src/qml/ChatUi/MemberAddInfoDialog.qml
            src/qml/ChatUi/AddMemberDialog.qml
            src/qml/ChatUi/SelectableText.qml
            src/qml/ChatUi/SessionLogsView.qml
            src/qml/ChatUi/DevToolsPanel.qml
            src/qml/ChatUi/DeliveryNotice.qml
            src/qml/ChatUi/AvailabilityNotice.qml
            src/qml/ChatUi/DeliveryStateView.qml
            src/qml/ChatUi/UnknownNetworkDialog.qml
    )
endif()
