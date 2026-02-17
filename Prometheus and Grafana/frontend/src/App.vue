<template>
  <div class="container">
    <h1>📝 Gestionnaire de Tâches</h1>

    <!-- Formulaire -->
    <div class="form">
      <h2 style="margin-bottom: 15px; color: #333;">
        {{ editingTodo ? 'Modifier la tâche' : 'Nouvelle tâche' }}
      </h2>
      <form @submit.prevent="submitForm">
        <div class="form-group">
          <label>Titre *</label>
          <input
            v-model="form.title"
            type="text"
            placeholder="Ex: Finir le projet"
            required
            maxlength="200"
          />
        </div>

        <div class="form-group">
          <label>Description</label>
          <textarea
            v-model="form.description"
            placeholder="Description détaillée de la tâche..."
            maxlength="1000"
          ></textarea>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>Priorité</label>
            <select v-model="form.priority">
              <option value="low">Basse</option>
              <option value="medium">Moyenne</option>
              <option value="high">Haute</option>
            </select>
          </div>

          <div class="form-group">
            <label>Date d'échéance</label>
            <input
              v-model="form.dueDate"
              type="date"
            />
          </div>
        </div>

        <div style="display: flex; gap: 10px;">
          <button type="submit" class="btn btn-primary">
            {{ editingTodo ? 'Mettre à jour' : 'Créer' }}
          </button>
          <button
            v-if="editingTodo"
            type="button"
            @click="cancelEdit"
            class="btn btn-secondary"
          >
            Annuler
          </button>
        </div>
      </form>
    </div>

    <!-- Liste des tâches -->
    <div>
      <h2 style="margin-bottom: 20px; color: #333;">
        Mes tâches ({{ todos.length }})
      </h2>

      <div v-if="loading" class="loading">
        Chargement...
      </div>

      <div v-else-if="error" class="error">
        {{ error }}
      </div>

      <ul v-else-if="todos.length > 0" class="todo-list">
        <li v-for="todo in todos" :key="todo._id" class="todo-item" :class="{ completed: todo.completed }">
          <div class="checkbox-wrapper">
            <input
              type="checkbox"
              :checked="todo.completed"
              @change="toggleTodo(todo)"
            />
            <span>{{ todo.completed ? 'Terminée' : 'En cours' }}</span>
          </div>

          <div class="todo-header">
            <div class="todo-title">{{ todo.title }}</div>
            <span class="todo-priority" :class="`priority-${todo.priority}`">
              {{ priorityLabels[todo.priority] }}
            </span>
          </div>

          <div v-if="todo.description" class="todo-description">
            {{ todo.description }}
          </div>

          <div class="todo-meta">
            <span v-if="todo.dueDate">
              📅 {{ formatDate(todo.dueDate) }}
            </span>
            <span>
              🕐 {{ formatDateTime(todo.createdAt) }}
            </span>
          </div>

          <div class="todo-actions">
            <button @click="editTodo(todo)" class="btn btn-secondary btn-sm">
              ✏️ Modifier
            </button>
            <button @click="deleteTodo(todo)" class="btn btn-danger btn-sm">
              🗑️ Supprimer
            </button>
          </div>
        </li>
      </ul>

      <div v-else class="empty">
        Aucune tâche pour le moment. Créez votre première tâche ! 🚀
      </div>
    </div>
  </div>
</template>

<script>
import axios from 'axios';

const API_URL = 'http://localhost:5000/api/todos';

export default {
  name: 'App',
  data() {
    return {
      todos: [],
      loading: false,
      error: null,
      editingTodo: null,
      form: {
        title: '',
        description: '',
        priority: 'medium',
        dueDate: ''
      },
      priorityLabels: {
        low: 'Basse',
        medium: 'Moyenne',
        high: 'Haute'
      }
    };
  },
  mounted() {
    this.fetchTodos();
  },
  methods: {
    async fetchTodos() {
      this.loading = true;
      this.error = null;
      try {
        const response = await axios.get(API_URL);
        this.todos = response.data;
      } catch (err) {
        this.error = 'Erreur lors du chargement des tâches';
        console.error(err);
      } finally {
        this.loading = false;
      }
    },

    async submitForm() {
      try {
        if (this.editingTodo) {
          await axios.put(`${API_URL}/${this.editingTodo._id}`, this.form);
        } else {
          await axios.post(API_URL, this.form);
        }
        this.resetForm();
        await this.fetchTodos();
      } catch (err) {
        this.error = 'Erreur lors de l\'enregistrement';
        console.error(err);
      }
    },

    async toggleTodo(todo) {
      try {
        await axios.patch(`${API_URL}/${todo._id}/toggle`);
        await this.fetchTodos();
      } catch (err) {
        this.error = 'Erreur lors de la mise à jour';
        console.error(err);
      }
    },

    editTodo(todo) {
      this.editingTodo = todo;
      this.form = {
        title: todo.title,
        description: todo.description || '',
        priority: todo.priority,
        dueDate: todo.dueDate ? todo.dueDate.split('T')[0] : ''
      };
      window.scrollTo({ top: 0, behavior: 'smooth' });
    },

    async deleteTodo(todo) {
      if (!confirm(`Supprimer la tâche "${todo.title}" ?`)) return;

      try {
        await axios.delete(`${API_URL}/${todo._id}`);
        await this.fetchTodos();
      } catch (err) {
        this.error = 'Erreur lors de la suppression';
        console.error(err);
      }
    },

    cancelEdit() {
      this.resetForm();
    },

    resetForm() {
      this.editingTodo = null;
      this.form = {
        title: '',
        description: '',
        priority: 'medium',
        dueDate: ''
      };
    },

    formatDate(dateString) {
      const options = { year: 'numeric', month: 'long', day: 'numeric' };
      return new Date(dateString).toLocaleDateString('fr-FR', options);
    },

    formatDateTime(dateString) {
      const options = {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      };
      return new Date(dateString).toLocaleDateString('fr-FR', options);
    }
  }
};
</script>
