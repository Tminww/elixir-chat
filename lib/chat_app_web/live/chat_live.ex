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
    message = %{username: socket.assigns.username, content: content}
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
    <div class="max-w-2xl mx-auto p-4">
      <h1 class="text-2xl font-bold mb-4">Чат ({@username})</h1>

      <div class="border rounded p-4 h-96 overflow-y-auto mb-4 bg-base-200" id="messages">
        <div :for={msg <- @messages} class="mb-2">
          <span class="font-bold">{msg.username}:</span> {msg.content}
        </div>
      </div>

      <form phx-submit="send_message" class="flex gap-2">
        <input
          type="text"
          name="message"
          placeholder="Напишите сообщение..."
          class="input input-bordered flex-1"
          autocomplete="off"
        />
        <button type="submit" class="btn btn-primary">Отправить</button>
      </form>
    </div>
    """
  end
end
