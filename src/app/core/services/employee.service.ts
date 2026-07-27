import { Injectable } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';
import { Page } from '../models/user.model';
import {
  Employee,
  EmployeeFacets,
  EmployeeRequest
} from '../models/employee.model';

@Injectable({ providedIn: 'root' })
export class EmployeeService {
  private readonly baseUrl = `${environment.apiUrl}/api/employes`;

  constructor(private http: HttpClient) {}

  getAll(params: {
    search?: string;
    site?: string;
    service?: string;
    statut?: string;
    page?: number;
    size?: number;
    sort?: string;
  } = {}): Observable<Page<Employee>> {
    let httpParams = new HttpParams()
      .set('page', params.page ?? 0)
      .set('size', params.size ?? 25)
      .set('sort', params.sort ?? 'nom,asc');

    if (params.search) httpParams = httpParams.set('search', params.search);
    if (params.site) httpParams = httpParams.set('site', params.site);
    if (params.service) httpParams = httpParams.set('service', params.service);
    if (params.statut) httpParams = httpParams.set('statut', params.statut);

    return this.http.get<Page<Employee>>(this.baseUrl, {
      params: httpParams
    });
  }

  getFacets(): Observable<EmployeeFacets> {
    return this.http.get<EmployeeFacets>(`${this.baseUrl}/facets`);
  }

  create(employee: EmployeeRequest): Observable<Employee> {
    return this.http.post<Employee>(this.baseUrl, employee);
  }

  update(id: number, employee: EmployeeRequest): Observable<Employee> {
    return this.http.put<Employee>(`${this.baseUrl}/${id}`, employee);
  }

  changeStatut(id: number, statut: string): Observable<Employee> {
    return this.http.patch<Employee>(
      `${this.baseUrl}/${id}/statut`,
      { statut }
    );
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/${id}`);
  }
}
