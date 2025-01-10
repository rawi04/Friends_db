import {
  Count,
  CountSchema,
  Filter,
  FilterExcludingWhere,
  repository,
  Where,
} from '@loopback/repository';
import {
  del,
  get,
  getModelSchemaRef,
  param,
  patch,
  post,
  put,
  requestBody,
  response,
} from '@loopback/rest';
import {Hobby} from '../models';
import {HobbyRepository} from '../repositories';

export class HobbyController {
  constructor(
    @repository(HobbyRepository)
    public hobbyRepository: HobbyRepository,
  ) {}

  @post('/hobbies')
  @response(200, {
    description: 'Hobby model instance',
    content: {'application/json': {schema: getModelSchemaRef(Hobby)}},
  })
  async create(
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(Hobby, {
            title: 'NewHobby',
            exclude: ['id'],
          }),
        },
      },
    })
    hobby: Omit<Hobby, 'id'>,
  ): Promise<Hobby> {
    return this.hobbyRepository.create(hobby);
  }

  @get('/hobbies/count')
  @response(200, {
    description: 'Hobby model count',
    content: {'application/json': {schema: CountSchema}},
  })
  async count(@param.where(Hobby) where?: Where<Hobby>): Promise<Count> {
    return this.hobbyRepository.count(where);
  }

  @get('/hobbies')
  @response(200, {
    description: 'Array of Hobby model instances',
    content: {
      'application/json': {
        schema: {
          type: 'array',
          items: getModelSchemaRef(Hobby, {includeRelations: true}),
        },
      },
    },
  })
  async find(@param.filter(Hobby) filter?: Filter<Hobby>): Promise<Hobby[]> {
    return this.hobbyRepository.find(filter);
  }

  @patch('/hobbies')
  @response(200, {
    description: 'Hobby PATCH success count',
    content: {'application/json': {schema: CountSchema}},
  })
  async updateAll(
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(Hobby, {partial: true}),
        },
      },
    })
    hobby: Hobby,
    @param.where(Hobby) where?: Where<Hobby>,
  ): Promise<Count> {
    return this.hobbyRepository.updateAll(hobby, where);
  }

  @get('/hobbies/{id}')
  @response(200, {
    description: 'Hobby model instance',
    content: {
      'application/json': {
        schema: getModelSchemaRef(Hobby, {includeRelations: true}),
      },
    },
  })
  async findById(
    @param.path.number('id') id: number,
    @param.filter(Hobby, {exclude: 'where'})
    filter?: FilterExcludingWhere<Hobby>,
  ): Promise<Hobby> {
    return this.hobbyRepository.findById(id, filter);
  }

  @patch('/hobbies/{id}')
  @response(204, {
    description: 'Hobby PATCH success',
  })
  async updateById(
    @param.path.number('id') id: number,
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(Hobby, {partial: true}),
        },
      },
    })
    hobby: Hobby,
  ): Promise<void> {
    await this.hobbyRepository.updateById(id, hobby);
  }

  @put('/hobbies/{id}')
  @response(204, {
    description: 'Hobby PUT success',
  })
  async replaceById(
    @param.path.number('id') id: number,
    @requestBody() hobby: Hobby,
  ): Promise<void> {
    await this.hobbyRepository.replaceById(id, hobby);
  }

  @del('/hobbies/{id}')
  @response(204, {
    description: 'Hobby DELETE success',
  })
  async deleteById(@param.path.number('id') id: number): Promise<void> {
    await this.hobbyRepository.deleteById(id);
  }
}
