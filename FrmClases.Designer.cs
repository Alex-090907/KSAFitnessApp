namespace KSAFitnessApp
{
    partial class FrmClases
    {
        private System.ComponentModel.IContainer components = null;

        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        private void InitializeComponent()
        {
            lblBuscar = new Label();
            txtBuscar = new TextBox();
            btnBuscar = new Button();
            dgvClases = new DataGridView();
            grpDatos = new GroupBox();
            lblNombre = new Label();
            txtNombre = new TextBox();
            lblInstructor = new Label();
            txtInstructor = new TextBox();
            lblHorario = new Label();
            dtpHorario = new DateTimePicker();
            lblCupo = new Label();
            nudCupo = new NumericUpDown();
            btnNuevo = new Button();
            btnGuardar = new Button();
            btnEliminar = new Button();
            btnCerrar = new Button();
            lblMensaje = new Label();
            ((System.ComponentModel.ISupportInitialize)dgvClases).BeginInit();
            grpDatos.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)nudCupo).BeginInit();
            SuspendLayout();
            // 
            // lblBuscar
            // 
            lblBuscar.AutoSize = true;
            lblBuscar.Location = new Point(20, 24);
            lblBuscar.Name = "lblBuscar";
            lblBuscar.Size = new Size(140, 15);
            lblBuscar.TabIndex = 0;
            lblBuscar.Text = "Buscar (clase/instructor)";
            // 
            // txtBuscar
            // 
            txtBuscar.Location = new Point(190, 20);
            txtBuscar.Name = "txtBuscar";
            txtBuscar.Size = new Size(300, 23);
            txtBuscar.TabIndex = 1;
            txtBuscar.KeyDown += txtBuscar_KeyDown;
            // 
            // btnBuscar
            // 
            btnBuscar.Location = new Point(500, 17);
            btnBuscar.Name = "btnBuscar";
            btnBuscar.Size = new Size(100, 28);
            btnBuscar.TabIndex = 2;
            btnBuscar.Text = "&Buscar";
            btnBuscar.UseVisualStyleBackColor = true;
            btnBuscar.Click += btnBuscar_Click;
            // 
            // dgvClases
            // 
            dgvClases.AllowUserToAddRows = false;
            dgvClases.AllowUserToDeleteRows = false;
            dgvClases.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dgvClases.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvClases.Location = new Point(20, 60);
            dgvClases.MultiSelect = false;
            dgvClases.Name = "dgvClases";
            dgvClases.ReadOnly = true;
            dgvClases.RowHeadersVisible = false;
            dgvClases.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            dgvClases.Size = new Size(840, 220);
            dgvClases.TabIndex = 3;
            dgvClases.SelectionChanged += dgvClases_SelectionChanged;
            // 
            // grpDatos
            // 
            grpDatos.Controls.Add(lblNombre);
            grpDatos.Controls.Add(txtNombre);
            grpDatos.Controls.Add(lblInstructor);
            grpDatos.Controls.Add(txtInstructor);
            grpDatos.Controls.Add(lblHorario);
            grpDatos.Controls.Add(dtpHorario);
            grpDatos.Controls.Add(lblCupo);
            grpDatos.Controls.Add(nudCupo);
            grpDatos.Location = new Point(20, 290);
            grpDatos.Name = "grpDatos";
            grpDatos.Size = new Size(840, 130);
            grpDatos.TabIndex = 4;
            grpDatos.TabStop = false;
            grpDatos.Tag = "Administrador,Encargado";
            grpDatos.Text = "Datos de la clase";
            // 
            // lblNombre
            // 
            lblNombre.AutoSize = true;
            lblNombre.Location = new Point(20, 28);
            lblNombre.Name = "lblNombre";
            lblNombre.Size = new Size(98, 15);
            lblNombre.TabIndex = 0;
            lblNombre.Text = "Nombre de la clase";
            // 
            // txtNombre
            // 
            txtNombre.Location = new Point(20, 48);
            txtNombre.MaxLength = 60;
            txtNombre.Name = "txtNombre";
            txtNombre.Size = new Size(250, 23);
            txtNombre.TabIndex = 1;
            // 
            // lblInstructor
            // 
            lblInstructor.AutoSize = true;
            lblInstructor.Location = new Point(290, 28);
            lblInstructor.Name = "lblInstructor";
            lblInstructor.Size = new Size(58, 15);
            lblInstructor.TabIndex = 2;
            lblInstructor.Text = "Instructor";
            // 
            // txtInstructor
            // 
            txtInstructor.Location = new Point(290, 48);
            txtInstructor.MaxLength = 60;
            txtInstructor.Name = "txtInstructor";
            txtInstructor.Size = new Size(250, 23);
            txtInstructor.TabIndex = 3;
            // 
            // lblHorario
            // 
            lblHorario.AutoSize = true;
            lblHorario.Location = new Point(560, 28);
            lblHorario.Name = "lblHorario";
            lblHorario.Size = new Size(105, 15);
            lblHorario.TabIndex = 4;
            lblHorario.Text = "Fecha y hora de inicio";
            // 
            // dtpHorario
            // 
            dtpHorario.CustomFormat = "dd/MM/yyyy HH:mm";
            dtpHorario.Format = DateTimePickerFormat.Custom;
            dtpHorario.Location = new Point(560, 48);
            dtpHorario.Name = "dtpHorario";
            dtpHorario.Size = new Size(200, 23);
            dtpHorario.TabIndex = 5;
            // 
            // lblCupo
            // 
            lblCupo.AutoSize = true;
            lblCupo.Location = new Point(20, 78);
            lblCupo.Name = "lblCupo";
            lblCupo.Size = new Size(34, 15);
            lblCupo.TabIndex = 6;
            lblCupo.Text = "Cupo";
            // 
            // nudCupo
            // 
            nudCupo.Location = new Point(20, 96);
            nudCupo.Maximum = new decimal(new int[] { 50, 0, 0, 0 });
            nudCupo.Minimum = new decimal(new int[] { 1, 0, 0, 0 });
            nudCupo.Name = "nudCupo";
            nudCupo.Size = new Size(100, 23);
            nudCupo.TabIndex = 7;
            nudCupo.Value = new decimal(new int[] { 10, 0, 0, 0 });
            // 
            // btnNuevo
            // 
            btnNuevo.Location = new Point(20, 435);
            btnNuevo.Name = "btnNuevo";
            btnNuevo.Size = new Size(120, 36);
            btnNuevo.TabIndex = 5;
            btnNuevo.Tag = "Administrador,Encargado";
            btnNuevo.Text = "&Nuevo";
            btnNuevo.UseVisualStyleBackColor = true;
            btnNuevo.Click += btnNuevo_Click;
            // 
            // btnGuardar
            // 
            btnGuardar.Location = new Point(150, 435);
            btnGuardar.Name = "btnGuardar";
            btnGuardar.Size = new Size(120, 36);
            btnGuardar.TabIndex = 6;
            btnGuardar.Tag = "Administrador,Encargado";
            btnGuardar.Text = "&Guardar";
            btnGuardar.UseVisualStyleBackColor = true;
            btnGuardar.Click += btnGuardar_Click;
            // 
            // btnEliminar
            // 
            btnEliminar.Location = new Point(280, 435);
            btnEliminar.Name = "btnEliminar";
            btnEliminar.Size = new Size(120, 36);
            btnEliminar.TabIndex = 7;
            btnEliminar.Tag = "Administrador";
            btnEliminar.Text = "&Eliminar";
            btnEliminar.UseVisualStyleBackColor = true;
            btnEliminar.Click += btnEliminar_Click;
            // 
            // btnCerrar
            // 
            btnCerrar.Location = new Point(740, 435);
            btnCerrar.Name = "btnCerrar";
            btnCerrar.Size = new Size(120, 36);
            btnCerrar.TabIndex = 8;
            btnCerrar.Text = "&Cerrar";
            btnCerrar.UseVisualStyleBackColor = true;
            btnCerrar.Click += btnCerrar_Click;
            // 
            // lblMensaje
            // 
            lblMensaje.Location = new Point(20, 485);
            lblMensaje.Name = "lblMensaje";
            lblMensaje.Size = new Size(840, 22);
            lblMensaje.TabIndex = 9;
            // 
            // FrmClases
            // 
            AutoScaleDimensions = new SizeF(7F, 15F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(880, 520);
            Controls.Add(lblMensaje);
            Controls.Add(btnCerrar);
            Controls.Add(btnEliminar);
            Controls.Add(btnGuardar);
            Controls.Add(btnNuevo);
            Controls.Add(grpDatos);
            Controls.Add(dgvClases);
            Controls.Add(btnBuscar);
            Controls.Add(txtBuscar);
            Controls.Add(lblBuscar);
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            MinimizeBox = false;
            Name = "FrmClases";
            StartPosition = FormStartPosition.CenterParent;
            Text = "Clases";
            Load += FrmClases_Load;
            ((System.ComponentModel.ISupportInitialize)dgvClases).EndInit();
            grpDatos.ResumeLayout(false);
            grpDatos.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)nudCupo).EndInit();
            ResumeLayout(false);
            PerformLayout();
        }

        private Label lblBuscar;
        private TextBox txtBuscar;
        private Button btnBuscar;
        private DataGridView dgvClases;
        private GroupBox grpDatos;
        private Label lblNombre;
        private TextBox txtNombre;
        private Label lblInstructor;
        private TextBox txtInstructor;
        private Label lblHorario;
        private DateTimePicker dtpHorario;
        private Label lblCupo;
        private NumericUpDown nudCupo;
        private Button btnNuevo;
        private Button btnGuardar;
        private Button btnEliminar;
        private Button btnCerrar;
        private Label lblMensaje;
    }
}