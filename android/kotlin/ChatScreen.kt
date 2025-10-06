import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Send
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.wear.compose.foundation.weight
import kotlin.text.isNotBlank

// Data class to represent a chat message
data class ChatMessage(
    val id: String,
    val text: String,
    val sender: Sender,
    val timestamp: Long = java.lang.System.currentTimeMillis()
)

// Enum to define the sender (user or bot)
enum class Sender {
    USER, BOT
}

@OptIn(androidx.compose.material3.ExperimentalMaterial3Api::class)
@androidx.compose.runtime.Composable
fun ChatScreen(modifier: Modifier = Modifier) {
    // Dummy list of messages for preview
    var messages by androidx.compose.runtime.remember {
        androidx.compose.runtime.mutableStateOf(
            kotlin.collections.listOf(
                ChatMessage("1", "Hello!", Sender.BOT),
                ChatMessage("2", "Hi there!", Sender.USER),
                ChatMessage("3", "How can I help you today?", Sender.BOT)
            )
        )
    }
    var currentMessageText by androidx.compose.runtime.remember { androidx.compose.runtime.mutableStateOf("") }

    androidx.compose.material3.Scaffold(
        topBar = {
            androidx.compose.material3.TopAppBar(
                title = { androidx.compose.material3.Text("ChatBot") },
                colors = androidx.compose.material3.TopAppBarDefaults.topAppBarColors(
                    containerColor = androidx.compose.material3.MaterialTheme.colorScheme.primary,
                    titleContentColor = androidx.compose.material3.MaterialTheme.colorScheme.onPrimary
                )
            )
        },
        bottomBar = {
            MessageInput(
                currentMessage = currentMessageText,
                onMessageChange = { currentMessageText = it },
                onSendMessage = {
                    if (currentMessageText.isNotBlank()) {
                        // Add user's message
                        messages = messages + ChatMessage(
                            (messages.size + 1).toString(),
                            currentMessageText,
                            Sender.USER
                        )
                        // TODO: Here you would typically send the message to your bot's logic
                        // and then receive a response to add to the 'messages' list.
                        // For this example, we'll simulate a bot response after a short delay.
                        // scope.launch {
                        // delay(1000)
                        // messages = messages + ChatMessage(
                        // (messages.size + 1).toString(),
                        // "I'm a bot response to: ${currentMessageText}",
                        // Sender.BOT
                        // )
                        // }
                        currentMessageText = ""
                    }
                }
            )
        }
    ) { paddingValues ->
        LazyColumn(
            modifier = modifier
                .fillMaxSize()
                .padding(paddingValues)
                .padding(8.dp),
            reverseLayout = true // To show newest messages at the bottom
        ) {
            items(messages.reversed()) { message -> // Display messages from newest to oldest
                MessageBubble(message = message)
            }
        }
    }
}

@androidx.compose.runtime.Composable
fun MessageBubble(message: ChatMessage) {
    androidx.compose.foundation.layout.Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp),
        horizontalArrangement = if (message.sender == Sender.USER) androidx.compose.foundation.layout.Arrangement.End else androidx.compose.foundation.layout.Arrangement.Start
    ) {
        androidx.compose.material3.Card(
            shape = RoundedCornerShape(
                topStart = if (message.sender == Sender.USER) 16.dp else 0.dp,
                topEnd = if (message.sender == Sender.USER) 0.dp else 16.dp,
                bottomStart = 16.dp,
                bottomEnd = 16.dp
            ),
            colors = androidx.compose.material3.CardDefaults.cardColors(
                containerColor = if (message.sender == Sender.USER) androidx.compose.material3.MaterialTheme.colorScheme.primaryContainer
                else androidx.compose.material3.MaterialTheme.colorScheme.secondaryContainer
            )
        ) {
            androidx.compose.material3.Text(
                text = message.text,
                modifier = Modifier.padding(12.dp),
                color = if (message.sender == Sender.USER) androidx.compose.material3.MaterialTheme.colorScheme.onPrimaryContainer
                else androidx.compose.material3.MaterialTheme.colorScheme.onSecondaryContainer
            )
        }
    }
}

@androidx.compose.runtime.Composable
fun MessageInput(
    currentMessage: String,
    onMessageChange: (String) -> Unit,
    onSendMessage: () -> Unit,
    modifier: Modifier = Modifier
) {
    androidx.compose.foundation.layout.Row(
        modifier = modifier
            .fillMaxWidth()
            .padding(8.dp)
            .background(androidx.compose.material3.MaterialTheme.colorScheme.surfaceVariant, RoundedCornerShape(24.dp)),
        verticalAlignment = Alignment.CenterVertically
    ) {
        androidx.compose.material3.TextField(
            value = currentMessage,
            onValueChange = onMessageChange,
            modifier = Modifier.weight(1f),
            placeholder = { androidx.compose.material3.Text("Type a message...") },
            colors = androidx.compose.material3.TextFieldDefaults.colors(
                focusedContainerColor = Color.Transparent,
                unfocusedContainerColor = Color.Transparent,
                disabledContainerColor = Color.Transparent,
                focusedIndicatorColor = Color.Transparent,
                unfocusedIndicatorColor = Color.Transparent,
                disabledIndicatorColor = Color.Transparent,
            ),
            maxLines = 3
        )
        androidx.compose.material3.IconButton(onClick = onSendMessage) {
            androidx.compose.material3.Icon(
                imageVector = Icons.Filled.Send,
                contentDescription = "Send message",
                tint = androidx.compose.material3.MaterialTheme.colorScheme.primary
            )
        }
    }
}

@Preview(showBackground = true)
@androidx.compose.runtime.Composable
fun ChatScreenPreview() {
    // You'd typically wrap this in your app's theme
    androidx.compose.material3.MaterialTheme {
        ChatScreen()
    }
}

@Preview(showBackground = true)
@androidx.compose.runtime.Composable
fun MessageBubbleUserPreview() {
    androidx.compose.material3.MaterialTheme {
        MessageBubble(message = ChatMessage("1", "Hello from user!", Sender.USER))
    }
}

@Preview(showBackground = true)
@androidx.compose.runtime.Composable
fun MessageBubbleBotPreview() {
    androidx.compose.material3.MaterialTheme {
        MessageBubble(message = ChatMessage("1", "Hello from bot!", Sender.BOT))
    }
}