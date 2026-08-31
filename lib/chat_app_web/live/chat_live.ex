defmodule ChatAppWeb.ChatLive do
  use ChatAppWeb, :live_view

  @topic "room:lobby"

  def mount(_params, _session, socket) do
    if connected?(socket), do: Phoenix.PubSub.subscribe(ChatApp.PubSub, @topic)

    socket =
      socket
      |> assign(:messages, [])
      |> assign(:username, "Гость#{:rand.uniform(1000)}")

    {:ok, socket}
  end

  def handle_event("send_message", %{"message" => content}, socket) when content != "" do
    message = %{
      username: socket.assigns.username,
      content: content,
      time: Calendar.strftime(DateTime.utc_now(), "%H:%M")
    }

    Phoenix.PubSub.broadcast(ChatApp.PubSub, @topic, {:new_message, message})
    {:noreply, socket}
  end

  def handle_event("send_message", _payload, socket) do
    {:noreply, socket}
  end

  def handle_info({:new_message, message}, socket) do
    {:noreply, update(socket, :messages, &(&1 ++ [message]))}
  end

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-slate-100 flex items-center justify-center p-4">
      <div class="w-full max-w-2xl h-[85vh] bg-white rounded-2xl shadow-xl border border-slate-200 flex flex-col overflow-hidden">
        <div class="bg-gradient-to-r from-indigo-600 to-violet-600 px-5 py-4 flex items-center justify-between shrink-0">
          <img src={~p"/images/logo.svg"} class="w-8 h-8" alt="Логотип" />
          <div class="flex items-center gap-2">
            <span class="w-2.5 h-2.5 rounded-full bg-emerald-400"></span>
            <h1 class="text-white font-semibold text-lg">Общий чат</h1>
          </div>
          <span class="text-xs text-white/80 bg-white/15 rounded-full px-3 py-1">
            вы: {@username}
          </span>
        </div>

        <div class="flex-1 overflow-y-auto px-4 py-4 space-y-3 bg-slate-50" id="messages">
          <div
            :if={@messages == []}
            class="h-full flex flex-col items-center justify-center text-slate-400 gap-2"
          >
            <span class="text-3xl">💬</span>
            <p class="text-sm">Пока тихо. Напишите первое сообщение.</p>
          </div>

          <div
            :for={{msg, index} <- Enum.with_index(@messages)}
            id={"msg-#{index}"}
            class={["flex gap-2 items-end", msg.username == @username && "justify-end"]}
          >
            <div
              :if={msg.username != @username}
              class={[
                "w-7 h-7 shrink-0 rounded-full flex items-center justify-center text-xs font-semibold text-white",
                avatar_color(msg.username)
              ]}
            >
              {String.first(msg.username)}
            </div>

            <div class={["flex flex-col max-w-[75%]", msg.username == @username && "items-end"]}>
              <span :if={msg.username != @username} class="text-xs text-slate-500 mb-0.5 ml-1">
                {msg.username}
              </span>
              <div class={[
                "px-4 py-2 text-sm shadow-sm",
                if(msg.username == @username,
                  do: "bg-indigo-600 text-white rounded-2xl rounded-br-md",
                  else: "bg-white text-slate-800 border border-slate-200 rounded-2xl rounded-bl-md"
                )
              ]}>
                {msg.content}
              </div>
              <span class="text-[11px] text-slate-400 mt-0.5 mx-1">{msg.time}</span>
            </div>
          </div>
        </div>

        <form
          phx-submit="send_message"
          class="border-t border-slate-200 p-3 flex gap-2 items-center shrink-0"
        >
          <input
            type="text"
            name="message"
            placeholder="Написать сообщение..."
            autocomplete="off"
            class="flex-1 rounded-full border border-slate-300 px-4 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent"
          />
          <button
            type="submit"
            class="w-10 h-10 shrink-0 rounded-full bg-indigo-600 hover:bg-indigo-700 transition-colors flex items-center justify-center text-white"
          >
            <.icon name="hero-paper-airplane-solid" class="w-4 h-4" />
          </button>
        </form>
      </div>
    </div>
    """
  end

  defp avatar_color(username) do
    colors = ~w(bg-rose-500 bg-amber-500 bg-emerald-500 bg-sky-500 bg-violet-500 bg-pink-500)
    index = :erlang.phash2(username, length(colors))
    Enum.at(colors, index)
  end
end
