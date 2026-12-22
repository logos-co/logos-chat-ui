#ifndef CHAT_BACKEND_H
#define CHAT_BACKEND_H

#include <QObject>
#include <QSet>
#include <QSortFilterProxyModel>
#include <QString>
#include <QDeadlineTimer>
#include <QHash>
#include <QTimer>
#include <QVariantList>
#include <functional>
#include "rep_ChatBackend_source.h"
#include "logos_module_context.h"
#include "ConversationListModel.h"
#include "MessageListModel.h"
#include "MemberListModel.h"
#include "NameBook.h"
#include "ErrorLog.h"
#include "SessionLogFiles.h"

class ChatBackend : public ChatBackendSimpleSource,
                    public LogosModuleContext
{
    Q_OBJECT
    // The conversation model reaches QML through a recency proxy, so the list is
    // sorted newest-first; the base type is what the host remotes to the replica.
    Q_PROPERTY(QAbstractItemModel* conversationModel READ conversationModel CONSTANT)
    Q_PROPERTY(MessageListModel* messageModel READ messageModel CONSTANT)
    Q_PROPERTY(MemberListModel* memberModel READ memberModel CONSTANT)

public:
    explicit ChatBackend(QObject* parent = nullptr);

    QAbstractItemModel* conversationModel() const;
    MessageListModel* messageModel() const;
    MemberListModel* memberModel() const;

    // Fires once the generated plugin glue has wired modules(); the typed
    // chat_module surface is live, so init + event subscriptions happen here.
    void onContextReady() override;

public slots:
    void createConversation(QString peerAddress) override;
    void createGroupConversation(QString name, QString description) override;
    void addGroupMembers(QString conversationId, QStringList peerAddresses) override;
    void sendMessage(QString conversationId, QString content) override;
    void selectConversation(QString conversationId) override;
    void saveMyAccountName(QString name) override;
    // Reloads the current conversation's roster into memberModel. A synchronous
    // module read, so never call it from inside a module event callback without
    // deferToEventLoop.
    void refreshMembers() override;
    void refreshSessionLogs() override;
    // A synchronous module read, so never call it from inside a module event
    // callback without deferToEventLoop.
    void refreshDebugData() override;
    void repairConversation(QString conversationId) override;
    void dismissRejoined(QString conversationId) override;
    void openRateLimitManager() override;

private:
    void initialiseModule();
    // Opens this run's logs: the chat module names the file it is writing, and
    // its directory is where this view writes beside it, for want of one of its
    // own. Reports rather than falls back when there is nowhere to write.
    void openRunLogs();
    // The one way a failure reaches anyone: it joins the retained list, goes into
    // this view's log, and reaches the strip. Every failing path calls this and
    // none of them classifies what it is reporting.
    void report(const QString& message);
    // A failed action and the module's account of it. An empty reason gets words
    // of its own rather than a dangling separator: it is what a call that never
    // reached the module leaves behind, which is the worst moment to say least.
    void reportFailure(const QString& action, const QString& reason);
    // Delivery's node runs, online or offline, so the module takes actions.
    bool deliveryRunning() const;
    // Starts asking the module whether it is still there. Until something asks,
    // a module that died is indistinguishable from an idle one, and the app goes
    // on looking connected until the next thing the user does times out.
    void startHealthProbe();
    // One probe's answer. Unanswered is the call failing, not the module saying
    // so: health() has no other return. Unreachable is nothing listening at the
    // module's address.
    void onHealthAnswer(bool answered, bool unreachable);
    void subscribeToEvents();
    // Asks the module for the name `address` set, into m_names. The module
    // answers from what it last read and re-reads a name older than half an
    // hour, so asking each time an address is shown keeps its name fresh.
    void lookUpName(const QString& address);
    void rehydrateConversations();
    // Reads this account's own address into the myAddress property. A
    // synchronous module read, so never call it from inside a module event
    // callback without deferToEventLoop.
    void refreshMyAddress();
    // Pushes the current conversation's group flag, display name, and description
    // as backend properties for the QML view to bind — see the .cpp for why the
    // view can't read them off the model directly.
    void syncCurrentConversationMeta();
    // Reads the current conversation's status into currentStatus,
    // currentRejoined and currentRepairing. A synchronous module read, so never call it from
    // inside a module event callback without deferToEventLoop.
    void refreshConvoStatus();
    // Loads a conversation's messages into messageModel and marks it loaded.
    // Leaves both as they were when the module could not be read, or when the
    // conversation stopped being current or a later load started while the
    // read waited.
    void showConversationMessages(const QString& convoId);

    // Runs `work` on the next event-loop turn. A module read (list_conversations/
    // get_messages) is a synchronous QtRO call; issuing one from inside a module
    // event callback re-enters the replica's socket-read handler while its read
    // notifier is disabled, so the reply only lands after the call's ~20s timeout
    // and the UI thread stalls. Deferring lets the callback return first.
    void deferToEventLoop(std::function<void()> work);

    // Event handlers. Each receives the event's positional argument list, in
    // the order declared in chat_module.lidl.
    void applyDeliveryState(const QString& state, const QString& detail, bool adopted);
    void applyAvailability(const QVariantMap& send, const QVariantMap& receive);
    void applyMessageReceived(const QVariantList& args);
    void applyMessageSent(const QVariantList& args);
    void applyMessageDelivered(const QVariantList& args);
    void applyConversationCreated(const QVariantList& args);
    void applyConversationUpdated(const QVariantList& args);
    void applyMembersChanged(const QVariantList& args);
    void applyConversationDeleted(const QVariantList& args);
    void applyConvoStatusChanged(const QVariantList& args);
    void applyConversationRejoined(const QVariantList& args);
    // Re-reads the debug data after an event in `convoId`, while it is shown
    // and on screen.
    void refreshDebugDataAfter(const QString& convoId);

    // Reads the chat module's status, for the availability in it.
    void refreshAvailability();
    // Keeps sendingResumesAt true to `sending` as time passes.
    void updateSendingResumesAt();
    // Reads from delivery which registry and application its rate limit is for,
    // unless it is known already.
    void readRateLimitScope();
    // Starts waiting for the answer to a request for the rate limit manager,
    // from the ticket intents_module gave for it.
    void followManagerRequest(const QString& ticket);
    // Reads the result of the open request, if it has one yet.
    void readManagerResult();
    // Drops the open request, if any, and shows `outcome` in its place.
    void setManagerOutcome(ManagerRequest outcome);

    // Every model names people from this one table.
    NameBook* m_names;
    ConversationListModel* m_conversationModel;
    // Sorts m_conversationModel newest-first for the view; the source keeps
    // insertion order and every internal edit stays on the source.
    QSortFilterProxyModel* m_conversationProxy;
    MessageListModel* m_messageModel;
    MemberListModel* m_memberModel;

    bool m_moduleInitialised = false;
    // Count thread and member list loads, so a load can tell a later one
    // started while it waited.
    quint64 m_threadLoads = 0;
    quint64 m_memberLoads = 0;
    quint64 m_statusLoads = 0;
    // Conversations rejoined since their note was dismissed or they needed
    // repair again.
    QSet<QString> m_rejoined;
    // Conversations this installation asked to repair, until the wait ends.
    QHash<QString, QDeadlineTimer> m_repairs;
    // Reads the status again when a repair's wait ends.
    QTimer* m_repairWait = nullptr;
    // Set once the initial snapshot has loaded; gates the reconnect resync in
    // applyDeliveryState so it doesn't fire during initial setup.
    bool m_initialSnapshotDone = false;

    ErrorLog m_errors;
    // The file each writer announced it is writing. Each fixes the naming its own
    // runs are grouped by, and they share one directory.
    QString m_moduleLogPath;
    QString m_viewLogPath;

    // Ends sendingResumesAt at the time it names.
    QTimer* m_resumeTimer = nullptr;
    QTimer* m_availabilityPoll = nullptr;

    // The rate limit delivery runs on, as its rlnState names it.
    QString m_rateLimitRegistry;
    QString m_rateLimitApplication;
    // Counts requests for the manager, so an answer to one that ended is
    // dropped.
    quint64 m_managerRequests = 0;
    // The open request, as intents_module names it and lets its result be read.
    QString m_managerHandle;
    QString m_managerReceipt;
    bool m_managerSubscribed = false;

    QTimer* m_healthProbe = nullptr;
    // Consecutive unanswered probes. Reset by any answer, so what it counts is a
    // module that has stopped answering rather than one slow reply.
    int m_healthMisses = 0;
};

#endif
