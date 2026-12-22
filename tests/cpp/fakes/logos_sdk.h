#pragma once

// Test double for the build-generated logos_sdk.h: a LogosModules whose
// chat_module answers from scripted state instead of over QtRO.
#include <QHash>
#include <QList>
#include <QString>
#include <QTimer>
#include <QVariant>
#include <QVariantList>
#include <functional>
#include <utility>
#include <optional>
#include <string>

struct LogosResult {
    bool success = false;
    QVariant value;
    QVariant error;

    template <typename T>
    T getError() const { return error.value<T>(); }
};

namespace logos {
struct CallError {
    std::string code;
    std::string message;
    bool ok() const { return code.empty(); }
};

template <typename T>
struct AsyncResult {
    T value{};
    CallError error;
    bool ok() const { return error.ok(); }
};
} // namespace logos

struct Timeout {
    explicit Timeout(int ms = 20000) : ms(ms) {}
    int ms;
};

class ChatModule {
public:
    struct Conversation {
        QString convo_id{};
        std::optional<QString> nickname{};
        qlonglong message_count{};
        qlonglong last_activity_ms{};
        QString kind{};
        std::optional<QString> protocol{};
        std::optional<QString> peer{};
        std::optional<QString> name{};
        std::optional<QString> description{};
        std::optional<QString> preview{};
        bool history_only{};
    };
    struct Message {
        bool from_self{};
        QString content{};
        qlonglong timestamp_ms{};
        std::optional<QString> sender{};
        std::optional<QString> message_id{};
        bool delivered{};
    };
    struct Status {
        qlonglong convo_count{};
        QString delivery_state{};
        QString detail{};
        bool delivery_adopted{};
        QVariantMap send{};
        QVariantMap receive{};
    };
    struct GroupMember {
        QString address{};
        bool pending{};
    };
    struct ChatConfig {
        std::optional<QString> delivery_preset{};
        std::optional<QString> log_level{};
        std::optional<QString> account{};
    };

    using EventCallback = std::function<void(const QVariantList&)>;

    // The delivery state status() reports, and the node it is on.
    QString deliveryState = QStringLiteral("initialising");
    bool deliveryAdopted = false;
    // Whether delivery can send and receive, as status() reports it.
    QVariantMap send;
    QVariantMap receive;
    // How many times status was asked for asynchronously.
    int statusReads = 0;
    // The address init settles on.
    QString address = QStringLiteral("fake-account-address-0123456789abcdef");
    QString logPath;
    // Runs while list_conversations is answering. The real client waits for a
    // reply in a nested event loop, which is where an event pushed meanwhile
    // is dispatched.
    std::function<void()> whileListingConversations;
    // What list_conversations answers.
    QList<Conversation> conversations;
    // What get_messages answers, for every conversation.
    QList<Message> messages;
    // Runs while get_messages is answering, after the answer is taken, the way
    // a select or an event runs while the real client waits for the reply.
    std::function<void()> whileReadingMessages;
    // What list_group_members answers, for every conversation.
    QList<GroupMember> members;
    // Runs while list_group_members is answering, after the answer is taken.
    std::function<void()> whileListingMembers;
    // The name each address set, as get_display_name answers it.
    QHash<QString, QString> displayNames;
    // The error code get_display_name fails with; it answers while empty.
    std::string displayNameError;
    // The reason set_display_name refuses a name with; it publishes while empty.
    QString setDisplayNameError;
    // The reason create_conversation fails with; it succeeds while empty.
    QString createConversationError;
    // How many create_conversation calls succeeded.
    int conversationsCreated = 0;
    // The addresses of each add_group_members call.
    QList<QStringList> membersAdded;
    // The delivery_preset init was called with.
    QString initialisedPreset;
    // How many times init was called.
    int initCalls = 0;
    // What get_debug_data answers, and how many times it was asked.
    QVariantMap debugData;
    int debugDataReads = 0;
    // What get_conversation_status answers, for every conversation.
    QString convoStatus = QStringLiteral("unknown");
    // The conversations repair_conversation was asked for.
    QStringList repairsAsked;

    void goOnline()
    {
        deliveryState = QStringLiteral("online");
        if (auto handler = m_handlers.value(QStringLiteral("delivery_state_changed")))
            handler({QStringLiteral("online"), QString(), deliveryAdopted});
    }
    void goOffline()
    {
        deliveryState = QStringLiteral("offline");
        if (auto handler = m_handlers.value(QStringLiteral("delivery_state_changed")))
            handler({QStringLiteral("offline"), QString(), deliveryAdopted});
    }

    // Reports that sending is off for `reason`, or on without one.
    void reportSending(const QString& reason, const QVariantMap& budget = {})
    {
        send = {{QStringLiteral("available"), reason.isEmpty()}};
        if (!reason.isEmpty())
            send.insert(QStringLiteral("reason"), reason);
        if (!budget.isEmpty())
            send.insert(QStringLiteral("budget"), budget);
        receive = {{QStringLiteral("available"), true}};
        emitEvent(QStringLiteral("delivery_state_changed"),
                  {deliveryState, QString(), deliveryAdopted, send, receive});
    }

    bool on(const QString& name, EventCallback cb)
    {
        m_handlers.insert(name, std::move(cb));
        return true;
    }
    // Delivers an event as the module pushes it.
    void emitEvent(const QString& name, const QVariantList& args)
    {
        if (auto handler = m_handlers.value(name))
            handler(args);
    }

    LogosResult init(const ChatConfig& config, logos::CallError* = nullptr)
    {
        ++initCalls;
        initialisedPreset = config.delivery_preset.value_or(QString());
        m_initialised = true;
        return {true, {}, {}};
    }
    LogosResult shutdown(logos::CallError* = nullptr)
    {
        m_initialised = false;
        return {true, {}, {}};
    }
    QString get_log_path(logos::CallError* = nullptr) { return logPath; }
    QString get_address(logos::CallError* = nullptr) { return m_initialised ? address : QString(); }
    QList<Conversation> list_conversations(logos::CallError* = nullptr)
    {
        if (whileListingConversations)
            whileListingConversations();
        return conversations;
    }
    Status status(logos::CallError* = nullptr) { return {0, deliveryState, QString(), deliveryAdopted, send, receive}; }
    void statusAsyncResult(std::function<void(logos::AsyncResult<Status>)> callback, Timeout = Timeout())
    {
        ++statusReads;
        logos::AsyncResult<Status> answer;
        answer.value = status();
        callback(answer);
    }
    void healthAsyncResult(std::function<void(logos::AsyncResult<bool>)>, Timeout = Timeout()) {}
    QList<Message> get_messages(const QString&, logos::CallError* = nullptr)
    {
        const QList<Message> answer = messages;
        if (whileReadingMessages)
            whileReadingMessages();
        return answer;
    }
    QList<GroupMember> list_group_members(const QString&, logos::CallError* = nullptr)
    {
        const QList<GroupMember> answer = members;
        if (whileListingMembers)
            whileListingMembers();
        return answer;
    }
    // Answers on a later turn of the event loop, as the real client does.
    void get_display_nameAsyncResult(const QString& address,
                                     std::function<void(logos::AsyncResult<QString>)> callback,
                                     Timeout = Timeout())
    {
        logos::AsyncResult<QString> answer;
        if (!displayNameError.empty())
            answer.error = { displayNameError, "the read failed" };
        else if (m_initialised)
            answer.value = displayNames.value(address);
        QTimer::singleShot(0, [callback, answer] { callback(answer); });
    }
    // Publishes on a later turn of the event loop and raises display_name_changed
    // for this account before answering, as the module does.
    void set_display_nameAsyncResult(const QString& name,
                                     std::function<void(logos::AsyncResult<LogosResult>)> callback,
                                     Timeout = Timeout())
    {
        QTimer::singleShot(0, [this, name, callback] {
            logos::AsyncResult<LogosResult> answer;
            if (!setDisplayNameError.isEmpty()) {
                answer.value = { false, {}, setDisplayNameError };
            } else {
                displayNames.insert(address, name.trimmed());
                emitEvent(QStringLiteral("display_name_changed"), { address, name.trimmed() });
                answer.value = { true, {}, {} };
            }
            callback(answer);
        });
    }
    LogosResult create_conversation(const QString&, logos::CallError* = nullptr)
    {
        if (!createConversationError.isEmpty())
            return {false, {}, createConversationError};
        ++conversationsCreated;
        return {true, {}, {}};
    }
    LogosResult create_group_conversation(const QString&, const QString&, logos::CallError* = nullptr)
    {
        return {true, {}, {}};
    }
    LogosResult add_group_members(const QString&, const QStringList& peerAddresses, logos::CallError* = nullptr)
    {
        membersAdded.append(peerAddresses);
        return {true, {}, {}};
    }
    LogosResult send_message(const QString&, const QString&, logos::CallError* = nullptr)
    {
        return {true, {}, {}};
    }
    LogosResult get_debug_data(const QString&, logos::CallError* = nullptr)
    {
        ++debugDataReads;
        return {true, debugData, {}};
    }

    QString get_conversation_status(const QString&, logos::CallError* = nullptr) { return convoStatus; }
    LogosResult repair_conversation(const QString& conversationId, logos::CallError* = nullptr)
    {
        repairsAsked.append(conversationId);
        return {true, {}, {}};
    }

private:
    QHash<QString, EventCallback> m_handlers;
    bool m_initialised = false;
};

class DeliveryModule {
public:
    // What rlnState answers, and how many times it was asked.
    QVariantMap rlnState;
    int rlnStateReads = 0;

    void rlnStateAsyncResult(std::function<void(logos::AsyncResult<LogosResult>)> callback, Timeout = Timeout())
    {
        ++rlnStateReads;
        logos::AsyncResult<LogosResult> answer;
        answer.value = {true, rlnState, {}};
        callback(answer);
    }
};

// The intents contract as intents_module answers it, for one request at a time.
class Intents {
public:
    // The reply to request; a call error instead when requestError is set.
    QString ticket = QStringLiteral(R"({"ok":true,"handle":"h1","receipt":"r1"})");
    std::string requestError;
    // The reply to result.
    QString outcome = QStringLiteral(R"({"ok":true,"state":"pending"})");
    // The intent and parameters of each request.
    QList<QPair<QString, QString>> requests;
    // The handle and receipt of each result read.
    QList<QPair<QString, QString>> resultReads;

    void settle(const QString& handle, const QString& result)
    {
        outcome = QStringLiteral(R"({"ok":true,"state":"settled","result":%1})").arg(result);
        for (const auto& handler : m_settled)
            handler(handle);
    }

    void onSettled(std::function<void(const QString&)> handler) { m_settled.append(std::move(handler)); }
    void requestAsyncResult(const QString& intent, const QString& params,
                            std::function<void(logos::AsyncResult<QString>)> callback, Timeout = Timeout())
    {
        requests.append({intent, params});
        logos::AsyncResult<QString> answer;
        if (requestError.empty())
            answer.value = ticket;
        else
            answer.error = {requestError, "the call failed"};
        callback(answer);
    }
    void resultAsyncResult(const QString& handle, const QString& receipt,
                           std::function<void(logos::AsyncResult<QString>)> callback, Timeout = Timeout())
    {
        resultReads.append({handle, receipt});
        logos::AsyncResult<QString> answer;
        answer.value = outcome;
        callback(answer);
    }

private:
    QList<std::function<void(const QString&)>> m_settled;
};

// What bind_intents hands out: a copy of it is still bound to the same module.
class IntentsClient {
public:
    explicit IntentsClient(Intents& module) : m_module(module) {}

    void onSettled(std::function<void(const QString&)> handler) { m_module.onSettled(std::move(handler)); }
    template <typename... Args>
    void requestAsyncResult(Args&&... args) { m_module.requestAsyncResult(std::forward<Args>(args)...); }
    template <typename... Args>
    void resultAsyncResult(Args&&... args) { m_module.resultAsyncResult(std::forward<Args>(args)...); }

private:
    Intents& m_module;
};

struct LogosModules {
    ChatModule chat_module;
    DeliveryModule delivery_module;
    Intents intents;

    IntentsClient bind_intents(const QString&) { return IntentsClient(intents); }
};
