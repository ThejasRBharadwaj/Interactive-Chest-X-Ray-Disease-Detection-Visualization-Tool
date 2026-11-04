package com.example.chestxray

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

private enum class AppModule(val title: String) { PATIENT("Patient"), DOCTOR("Doctor"), ADMIN("Admin") }

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MaterialTheme { ChestXRayApp() } }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun ChestXRayApp() {
    var selected by remember { mutableStateOf(AppModule.PATIENT) }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var message by remember { mutableStateOf("Connect the API and configure Supabase to enable authentication.") }
    val patientItems = listOf("Upload chest X-ray (JPEG/PDF)", "Diagnostic reports", "Grad-CAM visualization", "Historical scans & comparison", "Progression score history")
    val doctorItems = listOf("Authorized patient list", "Patient medical history", "X-ray and report viewer", "Clinical notes", "Recommendations")
    val adminItems = listOf("Usage dashboard", "User management", "Doctor approval", "Login/security events", "Model status")
    Scaffold(topBar = { TopAppBar(title = { Text("Interactive Chest X-Ray Tool") }) }) { padding ->
        LazyColumn(modifier = Modifier.padding(padding).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            item { Text("Research prototype • AI model integration pending", style = MaterialTheme.typography.bodyMedium) }
            item {
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    AppModule.values().forEach { module ->
                        FilterChip(selected == module, onClick = { selected = module }, label = { Text(module.title) })
                    }
                }
            }
            item { OutlinedTextField(value = email, onValueChange = { email = it }, label = { Text("Gmail / email") }, modifier = Modifier.fillMaxWidth()) }
            item { OutlinedTextField(value = password, onValueChange = { password = it }, label = { Text("Password") }, modifier = Modifier.fillMaxWidth()) }
            item { Button(onClick = { message = "Authentication API is not wired to this UI yet. See docs/AUTHENTICATION.md." }, modifier = Modifier.fillMaxWidth()) { Text("Login") } }
            item { OutlinedButton(onClick = { message = "Registration API is documented; connect ViewModel/API client before use." }, modifier = Modifier.fillMaxWidth()) { Text("Register") } }
            item { Text(message, color = MaterialTheme.colorScheme.secondary) }
            item { Text("${selected.title} module", style = MaterialTheme.typography.titleLarge) }
            items(when (selected) { AppModule.PATIENT -> patientItems; AppModule.DOCTOR -> doctorItems; AppModule.ADMIN -> adminItems }) { label ->
                Card(modifier = Modifier.fillMaxWidth()) { Text(label, modifier = Modifier.padding(16.dp)) }
            }
            item { Text("Mock predictions are not medical predictions. Do not use this prototype for diagnosis or treatment.", style = MaterialTheme.typography.bodySmall) }
        }
    }
}
