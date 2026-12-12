namespace KSAFitnessApp
{
    partial class FrmPrincipal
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
            lblTitulo = new Label();
            lblUsuarioRol = new Label();
            pnlModulos = new FlowLayoutPanel();
            btnSocios = new Button();
            btnClases = new Button();
            btnPagos = new Button();
            btnReportes = new Button();
            btnAnalisis = new Button();
            btnUsuarios = new Button();
            lblNota = new Label();
            btnCerrarSesion = new Button();
            pnlModulos.SuspendLayout();
            SuspendLayout();
            // 
            // lblTitulo
            // 
            lblTitulo.AutoSize = true;
            lblTitulo.Font = new Font("Segoe UI", 16F, FontStyle.Bold);
            lblTitulo.Location = new Point(20, 15);
            lblTitulo.Name = "lblTitulo";
            lblTitulo.Size = new Size(160, 30);
            lblTitulo.TabIndex = 0;
            lblTitulo.Text = "KSA Fitness App";
            // 
            // lblUsuarioRol
            // 
            lblUsuarioRol.AutoSize = true;
            lblUsuarioRol.Location = new Point(22, 55);
            lblUsuarioRol.Name = "lblUsuarioRol";
            lblUsuarioRol.Size = new Size(100, 15);
            lblUsuarioRol.TabIndex = 1;
            lblUsuarioRol.Text = "Usuario y rol";
            // 
            // pnlModulos
            // 
            pnlModulos.Controls.Add(btnSocios);
            pnlModulos.Controls.Add(btnClases);
            pnlModulos.Controls.Add(btnPagos);
            pnlModulos.Controls.Add(btnReportes);
            pnlModulos.Controls.Add(btnAnalisis);
            pnlModulos.Controls.Add(btnUsuarios);
            pnlModulos.Location = new Point(20, 90);
            pnlModulos.Name = "pnlModulos";
            pnlModulos.Size = new Size(700, 190);
            pnlModulos.TabIndex = 2;
            // 
            // btnSocios
            // 
            btnSocios.Font = new Font("Segoe UI", 11F);
            btnSocios.Margin = new Padding(8);
            btnSocios.Name = "btnSocios";
            btnSocios.Size = new Size(210, 70);
            btnSocios.TabIndex = 0;
            btnSocios.Tag = "Administrador,Encargado,Consulta";
            btnSocios.Text = "Socios";
            btnSocios.UseVisualStyleBackColor = true;
            btnSocios.Click += Modulo_Click;
            // 
            // btnClases
            // 
            btnClases.Font = new Font("Segoe UI", 11F);
            btnClases.Margin = new Padding(8);
            btnClases.Name = "btnClases";
            btnClases.Size = new Size(210, 70);
            btnClases.TabIndex = 1;
            btnClases.Tag = "Administrador,Encargado,Consulta";
            btnClases.Text = "Clases";
            btnClases.UseVisualStyleBackColor = true;
            btnClases.Click += Modulo_Click;
            // 
            // btnPagos
            // 
            btnPagos.Font = new Font("Segoe UI", 11F);
            btnPagos.Margin = new Padding(8);
            btnPagos.Name = "btnPagos";
            btnPagos.Size = new Size(210, 70);
            btnPagos.TabIndex = 2;
            btnPagos.Tag = "Administrador,Encargado";
            btnPagos.Text = "Pagos";
            btnPagos.UseVisualStyleBackColor = true;
            btnPagos.Click += Modulo_Click;
            // 
            // btnReportes
            // 
            btnReportes.Font = new Font("Segoe UI", 11F);
            btnReportes.Margin = new Padding(8);
            btnReportes.Name = "btnReportes";
            btnReportes.Size = new Size(210, 70);
            btnReportes.TabIndex = 3;
            btnReportes.Tag = "Administrador,Consulta";
            btnReportes.Text = "Reportes";
            btnReportes.UseVisualStyleBackColor = true;
            btnReportes.Click += Modulo_Click;
            // 
            // btnAnalisis
            // 
            btnAnalisis.Font = new Font("Segoe UI", 11F);
            btnAnalisis.Margin = new Padding(8);
            btnAnalisis.Name = "btnAnalisis";
            btnAnalisis.Size = new Size(210, 70);
            btnAnalisis.TabIndex = 4;
            btnAnalisis.Tag = "Administrador";
            btnAnalisis.Text = "Análisis";
            btnAnalisis.UseVisualStyleBackColor = true;
            btnAnalisis.Click += Modulo_Click;
            // 
            // btnUsuarios
            // 
            btnUsuarios.Font = new Font("Segoe UI", 11F);
            btnUsuarios.Margin = new Padding(8);
            btnUsuarios.Name = "btnUsuarios";
            btnUsuarios.Size = new Size(210, 70);
            btnUsuarios.TabIndex = 5;
            btnUsuarios.Tag = "Administrador";
            btnUsuarios.Text = "Usuarios";
            btnUsuarios.UseVisualStyleBackColor = true;
            btnUsuarios.Click += Modulo_Click;
            // 
            // lblNota
            // 
            lblNota.ForeColor = Color.DimGray;
            lblNota.Location = new Point(22, 300);
            lblNota.Name = "lblNota";
            lblNota.Size = new Size(600, 20);
            lblNota.TabIndex = 3;
            lblNota.Text = "Los módulos en gris no están disponibles para su rol.";
            // 
            // btnCerrarSesion
            // 
            btnCerrarSesion.Location = new Point(22, 340);
            btnCerrarSesion.Name = "btnCerrarSesion";
            btnCerrarSesion.Size = new Size(160, 38);
            btnCerrarSesion.TabIndex = 4;
            btnCerrarSesion.Text = "Cerrar sesión";
            btnCerrarSesion.UseVisualStyleBackColor = true;
            btnCerrarSesion.Click += btnCerrarSesion_Click;
            // 
            // FrmPrincipal
            // 
            AutoScaleDimensions = new SizeF(7F, 15F);
            AutoScaleMode = AutoScaleMode.Font;
            ClientSize = new Size(740, 410);
            Controls.Add(btnCerrarSesion);
            Controls.Add(lblNota);
            Controls.Add(pnlModulos);
            Controls.Add(lblUsuarioRol);
            Controls.Add(lblTitulo);
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            Name = "FrmPrincipal";
            StartPosition = FormStartPosition.CenterScreen;
            Text = "KSA Fitness App - Menú principal";
            Load += FrmPrincipal_Load;
            pnlModulos.ResumeLayout(false);
            ResumeLayout(false);
            PerformLayout();
        }

        private Label lblTitulo;
        private Label lblUsuarioRol;
        private FlowLayoutPanel pnlModulos;
        private Button btnSocios;
        private Button btnClases;
        private Button btnPagos;
        private Button btnReportes;
        private Button btnAnalisis;
        private Button btnUsuarios;
        private Label lblNota;
        private Button btnCerrarSesion;
    }
}