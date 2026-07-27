import { CommonModule } from '@angular/common';
import {
  Component,
  EventEmitter,
  Input,
  OnInit,
  Output
} from '@angular/core';
import {
  FormBuilder,
  FormGroup,
  ReactiveFormsModule,
  Validators
} from '@angular/forms';
import {
  Employee,
  EmployeeRequest
} from '../../../core/models/employee.model';
import { EmployeeService } from '../../../core/services/employee.service';

@Component({
  selector: 'app-personnel-form',
  standalone: true,
  imports: [CommonModule, ReactiveFormsModule],
  templateUrl: './personnel-form.component.html',
  styleUrls: [
    '../../employees/employee-form/employee-form.component.css'
  ]
})
export class PersonnelFormComponent implements OnInit {
  @Input() existingEmployee: Employee | null = null;
  @Output() closed = new EventEmitter<boolean>();

  form!: FormGroup;
  submitting = false;
  errorMessage = '';

  constructor(
    private formBuilder: FormBuilder,
    private employeeService: EmployeeService
  ) {}

  get isEdit(): boolean {
    return this.existingEmployee !== null;
  }

  ngOnInit(): void {
    this.form = this.formBuilder.group({
      nom: [
        this.existingEmployee?.nom ?? '',
        [Validators.required, Validators.maxLength(100)]
      ],
      prenom: [
        this.existingEmployee?.prenom ?? '',
        [Validators.maxLength(100)]
      ],
      matricule: [
        this.existingEmployee?.matricule ?? '',
        [Validators.required, Validators.maxLength(20)]
      ],
      email: [
        this.existingEmployee?.email ?? '',
        [Validators.email, Validators.maxLength(150)]
      ],
      fonction: [this.existingEmployee?.fonction ?? ''],
      site: [this.existingEmployee?.site ?? ''],
      service: [this.existingEmployee?.service ?? ''],
      dateRecrutement: [
        this.existingEmployee?.dateRecrutement ?? ''
      ],
      signataire: [this.existingEmployee?.signataire ?? ''],
      soldeConge: [
        this.existingEmployee?.soldeConge ?? 0,
        [Validators.min(0)]
      ],
      etat: [this.existingEmployee?.etat ?? 'Interne'],
      statut: [this.existingEmployee?.statut ?? 'Actif'],
      societe: [this.existingEmployee?.societe ?? 'ADWYA']
    });
  }

  hasError(controlName: string): boolean {
    const control = this.form.get(controlName);
    return !!control && control.touched && control.invalid;
  }

  fieldError(controlName: string, label: string): string {
    const control = this.form.get(controlName);
    if (!control?.errors || !control.touched) return '';
    if (control.errors['required']) return `${label} est obligatoire.`;
    if (control.errors['email']) return 'Adresse email invalide.';
    if (control.errors['maxlength']) {
      return `${label} est trop long.`;
    }
    if (control.errors['min']) {
      return `${label} ne peut pas être négatif.`;
    }
    return `${label} est invalide.`;
  }

  save(): void {
    if (this.form.invalid) {
      this.form.markAllAsTouched();
      this.errorMessage =
        'Veuillez corriger les champs en rouge ci-dessous.';
      return;
    }

    this.submitting = true;
    this.errorMessage = '';
    const value = this.form.getRawValue();

    const request: EmployeeRequest = {
      nom: value.nom,
      prenom: this.optional(value.prenom),
      matricule: value.matricule,
      email: this.optional(value.email),
      fonction: this.optional(value.fonction),
      site: this.optional(value.site),
      service: this.optional(value.service),
      dateRecrutement: this.optional(value.dateRecrutement),
      signataire: this.optional(value.signataire),
      soldeConge: value.soldeConge,
      etat: this.optional(value.etat),
      statut: this.optional(value.statut),
      societe: this.optional(value.societe)
    };

    const operation = this.existingEmployee
      ? this.employeeService.update(this.existingEmployee.id, request)
      : this.employeeService.create(request);

    operation.subscribe({
      next: () => this.closed.emit(true),
      error: error => {
        this.submitting = false;
        this.errorMessage =
          error?.error?.message ??
          'Une erreur est survenue pendant l’enregistrement.';
        console.error(error);
      }
    });
  }

  cancel(): void {
    this.closed.emit(false);
  }

  private optional(value: unknown): string | null {
    if (value === null || value === undefined) return null;
    const text = String(value).trim();
    return text || null;
  }
}
